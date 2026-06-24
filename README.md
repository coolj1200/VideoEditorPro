# VideoSnip (VideoEditorPro)

iOS 17+ SwiftUI video editing app with freemium monetization, built from the **Video Editing App Design** system.

## Setup

1. Open `VideoEditorPro.xcodeproj` in Xcode.
2. Add Swift Package: [RevenueCat/purchases-ios](https://github.com/RevenueCat/purchases-ios) (optional for local dev; mock subscriptions work without it).
3. Set your RevenueCat API key in `AppConfig.revenueCatAPIKey`.
4. Configure App Store Connect product + RevenueCat entitlement `pro`.
5. Build for **iPhone** simulator or device (iOS 17+).

## Free vs Pro

| Feature | Free | Pro |
|---------|------|-----|
| Edits per day | 1 | Unlimited |
| Max duration | 30s | Full length |
| Magic edit | On-device | Advanced |
| Captions | On-device Speech | + Claude rewrite |
| Export | Basic 9:16 | Advanced options |

## Project structure

```
VideoEditorPro/
├── App/           Entry, RootView, AppEnvironment
├── Features/      Home, Import, Editor, Export, Library, Settings, Paywall
├── Services/      Video, Speech, Export, Subscription, Storage
├── Models/        SwiftData + domain types
└── Utilities/     Design tokens, extensions, helpers
```

## Developer tools

Settings → **Developer** (Debug builds):

- Simulate Pro purchase
- Reset daily edit count
- Refresh subscription status
