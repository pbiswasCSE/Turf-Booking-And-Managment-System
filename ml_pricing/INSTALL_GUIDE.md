# Python Installation Guide

## Issue: Python 3.14 Beta Compatibility

You're using **Python 3.14 beta**, which has compatibility issues with older packages.

## Solution: Use Pre-built Wheels

I've updated `requirements.txt` to use the latest versions with pre-built wheels.

---

## Installation Steps

### Option 1: Install with Updated Requirements (Recommended)

```bash
cd c:\Users\Router\Desktop\turf_time\ml_pricing
pip install -r requirements.txt
```

This should work now with Python 3.14!

---

### Option 2: Use Python 3.11 or 3.12 (If Option 1 Fails)

If you still have issues, install Python 3.11 or 3.12:

1. **Download Python 3.12**: https://www.python.org/downloads/
2. **Install it** (make sure to check "Add to PATH")
3. **Create virtual environment**:
   ```bash
   cd c:\Users\Router\Desktop\turf_time\ml_pricing
   py -3.12 -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```

---

## Verify Installation

After installation, test it:

```bash
python -c "import sklearn; print(sklearn.__version__)"
python -c "import fastapi; print(fastapi.__version__)"
```

Should print version numbers without errors.

---

## Next Steps

Once packages are installed:

1. **Generate training data**:
   ```bash
   python generate_training_data.py
   ```

2. **Train model**:
   ```bash
   python train_model.py
   ```

3. **Start API server**:
   ```bash
   uvicorn api.main:app --reload
   ```

---

## Still Having Issues?

If you get any errors, share the error message and I'll help fix it!
