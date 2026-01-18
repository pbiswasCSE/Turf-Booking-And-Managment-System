"""
Train ML model to predict booking demand.
Uses Logistic Regression for fast, interpretable predictions.
"""

import pandas as pd
import numpy as np
import joblib
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import accuracy_score, precision_score, recall_score, classification_report

def train_model():
    """
    Train booking demand prediction model.
    Returns trained model and scaler.
    """
    
    print("📖 Loading training data...")
    df = pd.read_csv('booking_data.csv')
    
    # Separate features and target
    feature_columns = [
        'day_of_week',
        'hour_of_day',
        'is_weekend',
        'base_price',
        'average_booking_ratio',
        'previous_booking_count'
    ]
    
    X = df[feature_columns]
    y = df['booked']
    
    print(f"📊 Dataset: {len(df)} records")
    print(f"   Booked: {y.sum()} ({y.mean():.2%})")
    print(f"   Not Booked: {len(y) - y.sum()} ({1 - y.mean():.2%})")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    print(f"\n🔀 Split: {len(X_train)} train, {len(X_test)} test")
    
    # Scale features
    print("\n⚖️  Scaling features...")
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # Train model
    print("\n🤖 Training Logistic Regression model...")
    model = LogisticRegression(
        random_state=42,
        max_iter=1000,
        class_weight='balanced'  # Handle class imbalance
    )
    
    model.fit(X_train_scaled, y_train)
    
    # Evaluate
    print("\n📈 Evaluating model...")
    y_pred = model.predict(X_test_scaled)
    y_pred_proba = model.predict_proba(X_test_scaled)[:, 1]
    
    accuracy = accuracy_score(y_test, y_pred)
    precision = precision_score(y_test, y_pred)
    recall = recall_score(y_test, y_pred)
    
    print(f"\n✅ Model Performance:")
    print(f"   Accuracy:  {accuracy:.2%}")
    print(f"   Precision: {precision:.2%}")
    print(f"   Recall:    {recall:.2%}")
    
    print("\n📋 Classification Report:")
    print(classification_report(y_test, y_pred, target_names=['Not Booked', 'Booked']))
    
    # Feature importance
    print("\n🎯 Feature Importance:")
    for feature, coef in zip(feature_columns, model.coef_[0]):
        print(f"   {feature:25s}: {coef:+.4f}")
    
    # Save model and scaler
    print("\n💾 Saving model and scaler...")
    joblib.dump(model, 'booking_demand_model.pkl')
    joblib.dump(scaler, 'feature_scaler.pkl')
    
    print("✅ Model saved to: booking_demand_model.pkl")
    print("✅ Scaler saved to: feature_scaler.pkl")
    
    # Test predictions
    print("\n🧪 Sample Predictions:")
    
    test_cases = [
        {
            'name': 'Weekend Evening (High Demand)',
            'features': [6, 19, 1, 1000, 0.75, 8]
        },
        {
            'name': 'Weekday Morning (Low Demand)',
            'features': [2, 9, 0, 1000, 0.25, 2]
        },
        {
            'name': 'Friday Evening (Medium-High)',
            'features': [5, 18, 0, 1000, 0.55, 5]
        }
    ]
    
    for case in test_cases:
        features = np.array([case['features']])
        features_scaled = scaler.transform(features)
        probability = model.predict_proba(features_scaled)[0, 1]
        print(f"   {case['name']:30s}: {probability:.2%}")
    
    return model, scaler

if __name__ == '__main__':
    print("🚀 Starting ML Model Training\n")
    train_model()
    print("\n🎉 Training Complete!")
