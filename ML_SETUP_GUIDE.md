# 🚀 ML Dynamic Pricing Setup Guide

## What You Need to Do

Follow these steps to get the ML-powered dynamic pricing working:

---

## Step 1: Install Python Dependencies

Open a terminal in the `ml_pricing` folder and run:

```bash
cd c:\Users\Router\Desktop\turf_time\ml_pricing
pip install -r requirements.txt
```

**Note:** The requirements have been updated to use the latest versions with pre-built wheels, compatible with Python 3.14 beta.

**Expected output:** All packages installed successfully.

**If you get errors:** See `INSTALL_GUIDE.md` for troubleshooting.

---

## Step 2: Generate Training Data

Run the data generator:

```bash
python generate_training_data.py
```

**Expected output:** 
- Creates `booking_data.csv` with 5000 records
- Shows booking rate statistics

---

## Step 3: Train the ML Model

Run the training script:

```bash
python train_model.py
```

**Expected output:**
- Model accuracy > 70%
- Creates `booking_demand_model.pkl`
- Creates `feature_scaler.pkl`
- Shows sample predictions

---

## Step 4: Start the FastAPI Server

Run the API server:

```bash
uvicorn api.main:app --reload
```

**Expected output:**
- Server running at `http://localhost:8000`
- "ML model and scaler loaded successfully"

**Keep this terminal open!** The server needs to run while using the app.

---

## Step 5: Test the API (Optional)

Open a new terminal and test:

```bash
# Health check
curl http://localhost:8000/health

# Test low demand (should give discount)
curl -X POST http://localhost:8000/calculate-price -H "Content-Type: application/json" -d "{\"day_of_week\": 2, \"hour_of_day\": 9, \"is_weekend\": 0, \"base_price\": 1000, \"average_booking_ratio\": 0.2, \"previous_booking_count\": 1}"

# Test high demand (should give base price)
curl -X POST http://localhost:8000/calculate-price -H "Content-Type: application/json" -d "{\"day_of_week\": 6, \"hour_of_day\": 19, \"is_weekend\": 1, \"base_price\": 1000, \"average_booking_ratio\": 0.8, \"previous_booking_count\": 8}"
```

---

## Step 6: Run the Flutter App

In a new terminal:

```bash
cd c:\Users\Router\Desktop\turf_time
flutter run
```

**Make sure the FastAPI server is still running!**

---

## How It Works

### In the App:

1. **Open a turf booking screen**
2. **Select a date**
3. **See dynamic pricing:**
   - **Weekday mornings** → Big discounts (20-40% OFF)
   - **Weekend evenings** → Base price or higher
   - **Discount badges** appear on low-demand slots
   - **Strikethrough prices** show original price

### Pricing Logic:

- **Low Demand** (probability < 0.30): 10-40% discount
- **Normal Demand** (0.30-0.70): Base price
- **High Demand** (> 0.70): Base price

### What Gets Saved:

Each booking now includes:
- `totalPrice` - Dynamic price paid
- `originalPrice` - Base price before discount
- `discountApplied` - Discount percentage
- `bookingProbability` - ML prediction

---

## Troubleshooting

### ❌ "ML model not available"
- Make sure you ran `train_model.py`
- Check that `booking_demand_model.pkl` exists in `ml_pricing` folder

### ❌ "Connection refused" in Flutter app
- Make sure FastAPI server is running (`uvicorn api.main:app --reload`)
- Check server is at `http://localhost:8000`

### ❌ No discounts showing
- This is normal if all slots have high predicted demand
- Try selecting weekday morning slots (e.g., Tuesday 9 AM)

### ❌ Python package errors
- Make sure you're using Python 3.8+
- Try: `pip install --upgrade pip` then reinstall requirements

---

## Quick Test Scenario

**To see discounts in action:**

1. Start FastAPI server
2. Run Flutter app
3. Select any turf
4. Pick a **weekday date** (Monday-Thursday)
5. Look at **morning slots** (6 AM - 11 AM)
6. You should see **discount badges** and **lower prices**

**To see base pricing:**

1. Pick a **weekend date** (Saturday/Sunday)
2. Look at **evening slots** (5 PM - 9 PM)
3. You should see **base prices** (no discounts)

---

## Files Created

### Python ML System:
- `ml_pricing/requirements.txt` - Dependencies
- `ml_pricing/generate_training_data.py` - Data generator
- `ml_pricing/train_model.py` - Model trainer
- `ml_pricing/api/main.py` - FastAPI server
- `ml_pricing/README.md` - Detailed API docs

### Flutter Integration:
- `lib/models/dynamic_pricing_model.dart` - Pricing model
- `lib/services/ml_pricing_service.dart` - API client
- `lib/models/booking_model.dart` - Updated with ML fields
- `lib/screens/user/turf_booking_screen.dart` - Updated UI

---

## Next Steps (Optional Enhancements)

1. **Deploy FastAPI to cloud** (Heroku, Railway, AWS)
2. **Add surge pricing** for very high demand (>0.85)
3. **Improve ML model** with more features (weather, holidays)
4. **Add analytics dashboard** to track pricing effectiveness
5. **A/B testing** to optimize discount thresholds

---

## Need Help?

Check the detailed documentation:
- `ml_pricing/README.md` - Full API documentation
- `implementation_plan.md` - Complete technical details

The ML system is working if you see discount badges on low-demand slots! 🎉
