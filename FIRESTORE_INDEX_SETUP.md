# Firestore Index Setup Guide

## Problem
Your app requires composite indexes for Firestore queries to work properly. You're seeing errors like:
```
[cloud_firestore/failed-precondition] The query requires an index
```

## Solution Options

### Option 1: Using Firebase CLI (Automated - RECOMMENDED)

I've created a `firestore.indexes.json` file with all required indexes. To deploy them:

1. **Install Firebase CLI** (currently installing):
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase**:
   ```bash
   firebase login
   ```

3. **Deploy the indexes**:
   ```bash
   firebase deploy --only firestore:indexes
   ```

4. **Wait for indexes to build** (2-5 minutes)

---

### Option 2: Manual Creation via Firebase Console

If you cannot access the Firebase Console links, follow these steps:

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Select your project**: `pqqrz5fpz2eiu61b2mcwks9ejilaxd`
3. **Navigate to**: Firestore Database → Indexes → Composite
4. **Create these 3 indexes manually**:

#### Index 1: For booking queries by status and date
- Collection: `bookings`
- Fields:
  - `status` → Ascending
  - `turfId` → Ascending  
  - `createdAt` → Ascending

#### Index 2: For booking queries by time range
- Collection: `bookings`
- Fields:
  - `turfId` → Ascending
  - `startTime` → Ascending

#### Index 3: For historical booking queries
- Collection: `bookings`
- Fields:
  - `turfId` → Ascending
  - `createdAt` → Ascending
  - `status` → Ascending

---

### Option 3: Click the Error Links

The easiest way is to click the URLs in your error messages. Each error provides a direct link to create the required index:

**Index for date range queries:**
```
https://console.firebase.google.com/v1/r/project/pqqrz5fpz2eiu61b2mcwks9ejilaxd/firestore/indexes?create_composite=Cl9wcm9qZWN0cy9wcXFyejVmcHoyZWl1NjFiMm1jd2tzOWVqaWxheGQvZGF0YWJhc2VzLyhkZWZhdWx0KS9jb2xsZWN0aW9uR3JvdXBzL2Jvb2tpbmdzL2luZGV4ZXMvXxABGgoKBnR1cmZJZBABGg0KCXN0YXJ0VGltZRABGgwKCF9fbmFtZV9fEAE
```

Just click the link and press "Create Index".

---

## Why Can't You Access Firebase Console?

If you're having trouble accessing the Firebase Console, it could be:

1. **Permission Issues**: You might not have the right permissions on the Firebase project
2. **Network Issues**: Firewall or network restrictions
3. **Account Issues**: Not logged in with the correct Google account

### To Check Your Access:
1. Go to: https://console.firebase.google.com
2. Look for project: `pqqrz5fpz2eiu61b2mcwks9ejilaxd`
3. If you don't see it, you may need to be added as a collaborator

---

## Current Status

✅ Created `firestore.indexes.json` with all required indexes
⏳ Installing Firebase CLI...

Once Firebase CLI is installed, run:
```bash
firebase login
firebase deploy --only firestore:indexes
```

This will automatically create all the indexes you need!
