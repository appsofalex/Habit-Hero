# A Better Day - Habit Tracking App

A comprehensive habit tracking app built with SwiftUI and SwiftData, designed to help users build positive habits and stay motivated through gamification and analytics.

## Features

### Core Functionality
- **Habit Tracking**: Create, manage, and track daily habits
- **Mood Tracking**: Log daily mood to correlate with habit completion
- **Streak Tracking**: Maintain streaks for consistent habit completion
- **Points System**: Earn points for completing habits based on difficulty
- **Progress Analytics**: Detailed insights into habit performance and trends

### Premium Features (Monetization)
- **Unlimited Habits**: Free users limited to 5 habits, premium users unlimited
- **Advanced Analytics**: Detailed charts and insights for premium users
- **Custom Categories**: Organize habits with custom categories
- **Export Data**: Backup and export progress data
- **Priority Support**: Dedicated support for premium users
- **Premium Themes**: Beautiful themes and customization options
- **No Ads**: Ad-free experience for premium users

### Subscription Plans
- **Free**: Basic habit tracking with 5 habit limit
- **Monthly**: $4.99/month - Full premium access
- **Yearly**: $39.99/year - 33% savings
- **Lifetime**: $99.99 - One-time purchase

## Technical Architecture

### Data Models
- **Day**: Tracks daily completions, mood, and points
- **Thing**: Represents individual habits with categories and difficulty levels
- **UserProfile**: Manages user progress, subscriptions, and preferences

### Key Components
- **SwiftData**: Modern data persistence framework
- **SwiftUI**: Declarative UI framework
- **Charts**: iOS 16+ charting for analytics
- **UserNotifications**: Reminder system for habit completion

## App Structure

### Views
1. **TodayView**: Daily habit completion and mood tracking
2. **ThingsView**: Habit management with categories and filtering
3. **AnalyticsView**: Progress charts and insights
4. **RemindersView**: Notification settings and scheduling
5. **SettingsView**: User preferences and premium management
6. **PremiumView**: Subscription plans and feature showcase

### Navigation
- Tab-based navigation for easy access to all features
- NavigationView wrappers for proper iOS navigation patterns
- Modal presentations for add/edit flows

## Monetization Strategy

### Freemium Model
- **Free Tier**: Limited to 5 habits, basic analytics
- **Premium Tier**: Unlimited habits, advanced features
- **Subscription Options**: Monthly, yearly, and lifetime plans

### Revenue Streams
1. **Subscription Revenue**: Primary monetization through premium subscriptions
2. **Lifetime Purchases**: One-time revenue from lifetime subscriptions
3. **Potential Future**: In-app purchases for additional features

### User Engagement
- **Gamification**: Points, levels, and achievements
- **Streak Tracking**: Motivates consistent usage
- **Progress Visualization**: Charts and analytics keep users engaged
- **Social Features**: Share achievements and progress

## Development Setup

### Requirements
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Installation
1. Clone the repository
2. Open `A Better Day App.xcodeproj` in Xcode
3. Build and run on iOS simulator or device

### Dependencies
- SwiftData (built-in)
- SwiftUI (built-in)
- Charts (iOS 16+)

## Future Enhancements

### Planned Features
- **Social Features**: Share achievements with friends
- **Challenges**: Community challenges and competitions
- **AI Insights**: Personalized habit recommendations
- **Integration**: Health app and calendar integration
- **Widgets**: iOS home screen widgets for quick habit tracking

### Technical Improvements
- **StoreKit Integration**: Real in-app purchase implementation
- **Cloud Sync**: iCloud integration for data backup
- **Push Notifications**: Advanced notification scheduling
- **Accessibility**: Enhanced accessibility features

## Privacy & Security

### Data Handling
- All data stored locally on device
- No personal data transmitted to external servers
- Optional data export for user control
- Privacy-first design approach

### Permissions
- Notification permissions for reminders
- No location or personal data collection

## Support & Feedback

For support or feedback, please contact:
- Email: alexwalterswork@gmail.com
- GitHub Issues: [Repository Issues](https://github.com/alexwalters/a-better-day-app/issues)

## License

This project is proprietary software. All rights reserved.

---

**A Better Day** - Building better habits, one day at a time.

