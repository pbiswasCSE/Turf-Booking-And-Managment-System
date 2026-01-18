"""
Generate realistic historical booking data for ML model training.
Creates patterns based on day of week, time of day, and pricing.
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta

# Set random seed for reproducibility
np.random.seed(42)

def generate_booking_data(num_records=5000):
    """
    Generate synthetic booking data with realistic patterns.
    
    Patterns:
    - Weekends have higher booking rates
    - Evening hours (5 PM - 9 PM) are peak times
    - Lower prices increase booking probability
    - Historical trends affect current bookings
    """
    
    data = []
    
    # Simulate 180 days of historical data
    start_date = datetime.now() - timedelta(days=180)
    
    for _ in range(num_records):
        # Random date in the past 180 days
        random_days = np.random.randint(0, 180)
        booking_date = start_date + timedelta(days=random_days)
        
        # Extract features
        day_of_week = booking_date.weekday() + 1  # 1=Monday, 7=Sunday
        is_weekend = 1 if day_of_week >= 6 else 0
        
        # Random hour (6 AM to 11 PM)
        hour_of_day = np.random.randint(6, 23)
        
        # Base price varies by turf (500-2000 BDT)
        base_price = np.random.choice([500, 800, 1000, 1200, 1500, 2000])
        
        # Historical booking ratio (0-1) - simulated
        # Higher on weekends and peak hours
        base_ratio = 0.3
        if is_weekend:
            base_ratio += 0.2
        if 17 <= hour_of_day <= 21:  # Peak evening hours
            base_ratio += 0.25
        
        # Add some randomness
        average_booking_ratio = min(1.0, max(0.0, base_ratio + np.random.normal(0, 0.15)))
        
        # Previous booking count for same slot (0-10)
        # Correlated with booking ratio
        previous_booking_count = int(average_booking_ratio * 10 + np.random.randint(-2, 3))
        previous_booking_count = max(0, min(10, previous_booking_count))
        
        # Calculate booking probability
        booking_prob = 0.0
        
        # Weekend boost
        if is_weekend:
            booking_prob += 0.25
        
        # Peak hour boost (5 PM - 9 PM)
        if 17 <= hour_of_day <= 21:
            booking_prob += 0.30
        elif 14 <= hour_of_day <= 16:  # Afternoon
            booking_prob += 0.15
        elif hour_of_day < 10:  # Early morning
            booking_prob -= 0.15
        
        # Price sensitivity (higher price = lower booking)
        if base_price <= 800:
            booking_prob += 0.15
        elif base_price >= 1500:
            booking_prob -= 0.15
        
        # Historical trend influence
        booking_prob += average_booking_ratio * 0.3
        
        # Previous booking count influence
        booking_prob += (previous_booking_count / 10) * 0.2
        
        # Add randomness
        booking_prob += np.random.normal(0, 0.1)
        
        # Clamp to [0, 1]
        booking_prob = max(0.0, min(1.0, booking_prob))
        
        # Determine if booked (1) or not (0)
        booked = 1 if np.random.random() < booking_prob else 0
        
        data.append({
            'day_of_week': day_of_week,
            'hour_of_day': hour_of_day,
            'is_weekend': is_weekend,
            'base_price': base_price,
            'average_booking_ratio': round(average_booking_ratio, 3),
            'previous_booking_count': previous_booking_count,
            'booked': booked
        })
    
    return pd.DataFrame(data)

if __name__ == '__main__':
    print("🎲 Generating training data...")
    
    # Generate data
    df = generate_booking_data(5000)
    
    # Save to CSV
    output_file = 'booking_data.csv'
    df.to_csv(output_file, index=False)
    
    print(f"✅ Generated {len(df)} records")
    print(f"📊 Booking rate: {df['booked'].mean():.2%}")
    print(f"📁 Saved to: {output_file}")
    
    # Show sample
    print("\n📋 Sample data:")
    print(df.head(10))
    
    # Show statistics
    print("\n📈 Statistics:")
    print(df.describe())
