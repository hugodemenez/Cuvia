# Cuvia Development Guidelines

Cuvia is a native iOS wine cellar management app built with **SwiftUI** and **SwiftData**, targeting **iOS 18.4+**. It uses on-device AI for wine label scanning and analysis.

---

## Quick Reference

| Topic | Documentation |
|-------|---------------|
| Build & Testing | [docs/build-rules.md](docs/build-rules.md) |
| UI/UX Design | [docs/design-guidelines.md](docs/design-guidelines.md) |
| Code Conventions | [docs/coding-standards.md](docs/coding-standards.md) |

---

## Critical Rules

### 1. Build Verification

Run a build check **after completing all tasks**:

```bash
xcodebuild -scheme Cuvia -destination 'platform=iOS Simulator,name=iPhone 17' build
```

Fix all errors before marking tasks complete.

### 2. Testing Requirements

Write tests for **Models** and **Services** as part of task planning.

```bash
xcodebuild test -scheme Cuvia -destination 'platform=iOS Simulator,name=iPhone 17'
```

Include test writing in todo items when adding new Model or Service code.

### 3. Design System

- **Accent Color**: Burgundy (`#722F37`) - defined in Assets.xcassets
- **Color Scheme**: System-adaptive (light/dark mode)
- **Styling**: Native iOS components only
- **Typography**: System fonts with semantic text styles
- **Icons**: SF Symbols only

### 4. Best Practices

Always use the **latest Swift and SwiftUI best practices**:

- Swift concurrency (`async/await`) over completion handlers
- `@Observable` macro over `ObservableObject`
- SwiftData over Core Data
- Modern iOS 18.4+ APIs when beneficial

---

## Project Structure

```
Cuvia/
├── CuviaApp.swift
├── Models/               # SwiftData models
│   └── Enums/
├── Views/                # SwiftUI views
│   ├── Scanner/
│   └── ...
├── Services/             # Business logic
└── Assets.xcassets/      # Colors, images

CuviaTests/
└── CuviaTests.swift      # Model & Service tests
```

---

## App Architecture

### Navigation

- 3 tabs: **Cellar**, **Discover (Pairings)**, **Profile**
- Scanning triggered from Cellar tab via "+" menu

### Core Models

- `Wine` - Main wine entity
- `Producer` - Wine producer/winery
- `Region` - Geographic region
- `Grape` - Grape variety
- `TastingNote` - Tasting notes
- `CellarEntry` - Cellar inventory
- `LabelImage` - Scanned label images
- `UserPreferences` - User settings

### Enums

- `WineColor` - 7 wine types (red, white, rosé, sparkling, orange, fortified, dessert)
- `WineSubStyle` - 20+ wine sub-styles
- `StorageCondition` - Storage conditions
- `GrapeColor` - Grape colors

### Services

- `CameraService` - Camera capture
- `LabelDetectionService` - Label detection
- `WineLabelScanner` - AI label analysis
- `ImageCompressionService` - Image optimization
- `WineStyleDetector` - Wine type detection
- `CurrencyService` - Currency conversion
