# StoreKit Configuration for Rytm Pro

## 🚀 Quick Setup

### 1. Enable StoreKit Testing
1. Open Xcode
2. Go to **Product** → **Scheme** → **Edit Scheme**
3. Select **Run** in the left panel
4. Go to **Options** tab
5. Set **StoreKit Configuration** to `HabitFlow.storekit`

### 2. Test Purchases in Simulator
- **Monthly:** $4.99/month (7-day free trial)
- **Yearly:** $29.99/year (7-day free trial, 50% savings)
- **Lifetime:** $49.99 one-time purchase

### 3. Testing Purchase Flow
1. Run app in iOS Simulator
2. Go to Profile → Upgrade to Rytm Pro
3. Select any subscription plan
4. Tap "Start Free Trial" or "Get Lifetime Access"
5. StoreKit will show a test purchase dialog
6. Click "Subscribe" or "Buy" to complete

### 4. Test Features
After purchasing, these features should unlock:
- ✅ Unlimited habits (vs 5 free)
- ✅ Advanced analytics & insights
- ✅ Premium themes
- ✅ Data export (CSV, JSON, PDF)
- ✅ Smart notifications
- ✅ Habit templates
- ✅ AI-powered insights
- ✅ Interactive widgets

## 🏪 App Store Connect Setup

### For Real Purchases (Production):

#### 1. Create App in App Store Connect
1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app with bundle ID: `com.yourteam.rytm`
3. Fill in app information

#### 2. Create In-App Purchases
Create these exact Product IDs:
- `rytm_pro_monthly` - Auto-renewable subscription (1 month)
- `rytm_pro_yearly` - Auto-renewable subscription (1 year)  
- `rytm_pro_lifetime` - Non-consumable purchase

#### 3. Subscription Group
- Create subscription group: "Rytm Pro"
- Add monthly and yearly subscriptions
- Set pricing tiers

#### 4. App Review
- Submit for review with subscription metadata
- Include screenshots showing premium features
- Provide test account for review team

## 💰 Pricing Strategy

### Current Pricing (Optimized for Revenue):
- **Monthly:** $4.99 → $59.88/year
- **Yearly:** $29.99 → 50% savings vs monthly
- **Lifetime:** $49.99 → Great value proposition

### Revenue Optimization:
- 7-day free trial increases conversions
- Yearly plan positioned as best value (50% off)
- Lifetime creates urgency and higher LTV
- Family sharing enabled for subscriptions

## 🛠️ Development Notes

### Current Implementation:
- Full StoreKit 2 integration
- Premium feature gating throughout app
- Haptic feedback for purchase success/failure
- Subscription status monitoring
- Restore purchases functionality
- Transaction verification

### Testing Commands:
```bash
# Build and test
xcodebuild -scheme HabitFlow build

# Test in simulator
open -a Simulator
```

## 📊 Analytics to Track:
- Trial-to-paid conversion rate
- Monthly vs yearly preference
- Feature usage by subscription tier
- Churn rate and retention
- Revenue per user (ARPU)

## 🔐 Security:
- Transaction verification implemented
- Receipt validation on device
- Subscription status sync
- Secure premium feature checks