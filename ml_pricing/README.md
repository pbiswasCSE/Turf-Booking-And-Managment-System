# ML Dynamic Pricing for Turf Booking

This directory contains the machine learning components for dynamic pricing.

## Quick Start

### 1. Install Dependencies

```bash
cd ml_pricing
pip install -r requirements.txt
```

### 2. Generate Training Data

```bash
python generate_training_data.py
```

This creates `booking_data.csv` with ~5000 synthetic booking records.

### 3. Train ML Model

```bash
python train_model.py
```

This trains a Logistic Regression model and saves:
- `booking_demand_model.pkl` - Trained model
- `feature_scaler.pkl` - Feature scaler

### 4. Run FastAPI Server

```bash
uvicorn api.main:app --reload
```

Server runs at: `http://localhost:8000`

API Documentation: `http://localhost:8000/docs`

## API Endpoints

### Health Check
```bash
GET http://localhost:8000/health
```

### Predict Demand
```bash
POST http://localhost:8000/predict-demand
Content-Type: application/json

{
  "day_of_week": 6,
  "hour_of_day": 19,
  "is_weekend": 1,
  "base_price": 1000,
  "average_booking_ratio": 0.65,
  "previous_booking_count": 7
}
```

**Response:**
```json
{
  "booking_probability": 0.78
}
```

### Calculate Dynamic Price
```bash
POST http://localhost:8000/calculate-price
Content-Type: application/json

{
  "day_of_week": 2,
  "hour_of_day": 10,
  "is_weekend": 0,
  "base_price": 1000,
  "average_booking_ratio": 0.25,
  "previous_booking_count": 2
}
```

**Response:**
```json
{
  "booking_probability": 0.23,
  "dynamic_price": 680.0,
  "base_price": 1000.0,
  "discount_percentage": 32,
  "pricing_tier": "low_demand"
}
```

## Features Used by ML Model

1. **day_of_week** (1-7): Monday=1, Sunday=7
2. **hour_of_day** (0-23): Hour of the booking slot
3. **is_weekend** (0/1): Weekend flag
4. **base_price**: Original price per hour
5. **average_booking_ratio** (0-1): Historical booking rate (last 30 days)
6. **previous_booking_count** (0-10): Number of previous bookings for same slot

## Dynamic Pricing Logic

- **Low Demand** (probability < 0.30): 10-40% discount
- **Normal Demand** (0.30-0.70): Base price
- **High Demand** (> 0.70): Base price

## Testing

Test the API with curl:

```bash
# Low demand scenario (weekday morning)
curl -X POST http://localhost:8000/calculate-price \
  -H "Content-Type: application/json" \
  -d '{"day_of_week": 2, "hour_of_day": 9, "is_weekend": 0, "base_price": 1000, "average_booking_ratio": 0.2, "previous_booking_count": 1}'

# High demand scenario (weekend evening)
curl -X POST http://localhost:8000/calculate-price \
  -H "Content-Type: application/json" \
  -d '{"day_of_week": 6, "hour_of_day": 19, "is_weekend": 1, "base_price": 1000, "average_booking_ratio": 0.8, "previous_booking_count": 9}'
```

## Troubleshooting

**Model not found error:**
- Make sure you ran `train_model.py` first
- Check that `booking_demand_model.pkl` and `feature_scaler.pkl` exist

**Import errors:**
- Verify all dependencies installed: `pip install -r requirements.txt`

**Port already in use:**
- Change port: `uvicorn api.main:app --port 8001`
