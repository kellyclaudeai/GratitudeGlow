# GratitudeGlow - Planning Artifacts

## PRD

### Overview
Daily affirmations and gratitude journaling app promoting mental wellness and positive thinking.

### Target Audience
- Adults seeking mental wellness tools
- People building positive habits
- Therapy/self-help practitioners
- Anyone experiencing anxiety or low mood

### Features
**Free Tier:**
- 1 daily gratitude entry
- 10 free affirmations (rotating daily)
- Basic streak tracking
- Simple journal interface

**Premium ($6.99/month or $49.99/year):**
- Unlimited daily entries
- 200+ curated affirmations across categories
- Custom affirmations
- Daily affirmation notifications
- Mood tracking with trends
- Export journal to PDF
- Beautiful themes
- Search & filter entries
- Reflection prompts

### Monetization
Freemium, 7-day free trial, subscription via RevenueCat

## UX Spec

### Color Palette
- Primary: Soft Pink (#FFB6C1)
- Secondary: Lavender (#E6E6FA)
- Accent: Gold (#FFD700)
- Background: Cream (#FFF8DC)
- Text: Dark Gray (#2C3E50)

### Screens (6)
1. **Home/Today**: Today's affirmation card, quick gratitude entry
2. **Journal**: Timeline of past entries with mood indicators
3. **Affirmations Library**: Categorized affirmations (Love, Success, Health, etc.)
4. **Stats**: Streak, entries count, mood trends chart
5. **Settings**: Notifications, themes, subscription
6. **Paywall**: Feature comparison, pricing, testimonials

### Design Style
Soft, warm, feminine aesthetic. Handwritten fonts for affirmations. Card-based layout. Gentle animations.

## Architecture

### Tech Stack
- Swift 6.0, SwiftUI, iOS 17+
- RevenueCat, StoreKit 2
- Core Data for journal entries
- UserNotifications

### Models
- JournalEntry (date, text, mood, affirmationIDs)
- Affirmation (text, category, isPremium)
- MoodType (happy, grateful, calm, anxious, sad, etc.)

### Services
- JournalManager (CRUD operations)
- AffirmationManager (library, daily rotation)
- SubscriptionManager (RevenueCat)
- NotificationManager (daily reminders)

### Views
- TodayView (main), JournalView, AffirmationsView, StatsView, SettingsView, PaywallView
