"""
FastAPI server for ML-powered dynamic pricing.
Provides endpoints for demand prediction and price calculation.
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
import joblib
import numpy as np
from typing import Optional
import os

# Initialize FastAPI app
app = FastAPI(
    title="Turf Booking Dynamic Pricing API",
    description="ML-powered demand prediction and dynamic pricing for turf bookings",
    version="1.0.0"
)

# Enable CORS for Flutter app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify Flutter app origin
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load ML model and scaler at startup
MODEL_PATH = os.path.join(os.path.dirname(__file__), '..', 'booking_demand_model.pkl')
SCALER_PATH = os.path.join(os.path.dirname(__file__), '..', 'feature_scaler.pkl')

try:
    model = joblib.load(MODEL_PATH)
    scaler = joblib.load(SCALER_PATH)
    print("[OK] ML model and scaler loaded successfully")
except Exception as e:
    print(f"[ERROR] Error loading model: {e}")
    model = None
    scaler = None

# Request/Response Models
class DemandPredictionRequest(BaseModel):
    """Request model for demand prediction"""
    day_of_week: int = Field(..., ge=1, le=7, description="Day of week (1=Monday, 7=Sunday)")
    hour_of_day: int = Field(..., ge=0, le=23, description="Hour of day (0-23)")
    is_weekend: int = Field(..., ge=0, le=1, description="Is weekend (0=No, 1=Yes)")
    base_price: float = Field(..., gt=0, description="Base price per hour")
    average_booking_ratio: float = Field(..., ge=0, le=1, description="Average booking ratio (last 30 days)")
    previous_booking_count: int = Field(..., ge=0, description="Previous booking count for this slot")

class DemandPredictionResponse(BaseModel):
    """Response model for demand prediction"""
    booking_probability: float = Field(..., description="Predicted booking probability (0-1)")

class PriceCalculationResponse(BaseModel):
    """Response model for price calculation"""
    booking_probability: float = Field(..., description="Predicted booking probability")
    dynamic_price: float = Field(..., description="Calculated dynamic price")
    base_price: float = Field(..., description="Original base price")
    discount_percentage: int = Field(..., description="Discount percentage (0 if no discount)")
    pricing_tier: str = Field(..., description="Pricing tier: low_demand, normal, high_demand")

# Helper Functions
def calculate_dynamic_price(probability: float, base_price: float) -> dict:
    """
    Calculate dynamic price based on booking probability.
    
    Pricing Logic:
    - probability < 0.30: Apply discount (10-40%)
    - probability 0.30-0.70: Base price
    - probability > 0.70: Base price (optional: mild surge)
    
    Returns dict with price details
    """
    
    if probability < 0.30:
        # Low demand - apply discount
        # Scale discount: lower probability = higher discount
        # probability 0.0 -> 40% discount
        # probability 0.29 -> 10% discount
        discount_pct = int(40 - (probability / 0.30) * 30)
        discount_pct = max(10, min(40, discount_pct))  # Clamp to 10-40%
        
        dynamic_price = base_price * (1 - discount_pct / 100)
        pricing_tier = "low_demand"
        
    elif probability > 0.70:
        # High demand - base price or mild surge
        # For now, keep base price (can add surge later)
        discount_pct = 0
        dynamic_price = base_price
        pricing_tier = "high_demand"
        
    else:
        # Normal demand - base price
        discount_pct = 0
        dynamic_price = base_price
        pricing_tier = "normal"
    
    return {
        "dynamic_price": round(dynamic_price, 2),
        "discount_percentage": discount_pct,
        "pricing_tier": pricing_tier
    }

# API Endpoints
@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "Turf Booking Dynamic Pricing API",
        "status": "running",
        "model_loaded": model is not None
    }

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    if model is None or scaler is None:
        raise HTTPException(status_code=503, detail="ML model not loaded")
    
    return {
        "status": "healthy",
        "model_loaded": True,
        "scaler_loaded": True
    }

@app.post("/predict-demand", response_model=DemandPredictionResponse)
async def predict_demand(request: DemandPredictionRequest):
    """
    Predict booking demand probability.
    
    Returns probability between 0 and 1.
    """
    
    if model is None or scaler is None:
        raise HTTPException(status_code=503, detail="ML model not available")
    
    try:
        # Prepare features in correct order
        features = np.array([[
            request.day_of_week,
            request.hour_of_day,
            request.is_weekend,
            request.base_price,
            request.average_booking_ratio,
            request.previous_booking_count
        ]])
        
        # Scale features
        features_scaled = scaler.transform(features)
        
        # Predict probability
        probability = float(model.predict_proba(features_scaled)[0, 1])
        
        return DemandPredictionResponse(booking_probability=probability)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Prediction error: {str(e)}")

@app.post("/calculate-price", response_model=PriceCalculationResponse)
async def calculate_price(request: DemandPredictionRequest):
    """
    Calculate dynamic price based on predicted demand.
    
    Returns dynamic price with discount information.
    """
    
    if model is None or scaler is None:
        raise HTTPException(status_code=503, detail="ML model not available")
    
    try:
        # Prepare features
        features = np.array([[
            request.day_of_week,
            request.hour_of_day,
            request.is_weekend,
            request.base_price,
            request.average_booking_ratio,
            request.previous_booking_count
        ]])
        
        # Scale and predict
        features_scaled = scaler.transform(features)
        probability = float(model.predict_proba(features_scaled)[0, 1])
        
        # Calculate dynamic price
        price_details = calculate_dynamic_price(probability, request.base_price)
        
        return PriceCalculationResponse(
            booking_probability=probability,
            dynamic_price=price_details["dynamic_price"],
            base_price=request.base_price,
            discount_percentage=price_details["discount_percentage"],
            pricing_tier=price_details["pricing_tier"]
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Price calculation error: {str(e)}")

# Run with: uvicorn api.main:app --reload
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
