# Cuvia iOS App - Development Progress

> Last updated: January 7, 2026

## Project Overview

**Cuvia** is a native iOS wine app for understanding, remembering, and exploring wine using on-device AI.

### Key Technical Decisions

| Decision | Choice |
|----------|--------|
| Minimum iOS | 18.4+ (for Apple Foundation Models) |
| UI Framework | SwiftUI |
| Persistence | SwiftData + CloudKit |
| On-device AI | Apple Foundation Models, fallback to OpenAI/Perplexity via backend |
| Backend | Vercel Edge Functions |
| Payments | Native StoreKit 2 (no RevenueCat) |
| Auth | Sign in with Apple (optional, only for subscriptions) |
| Monetization | Freemium (5 free scans, then pay-as-you-go or unlimited subscription) |
| Testing | Swift Testing framework |

---

## Phase 1: Foundation & Core Data Models

### Status: 🟢 Code Complete (Awaiting Xcode Integration)

### Completed Tasks

#### Models (All Complete)
- [x] `Wine.swift` - Core wine model with UUID, relationships, color+subStyle hierarchy, favorites, scanSource
- [x] `Producer.swift` - Wine producer with name, country, website
- [x] `Region.swift` - Hierarchical regions (parentRegion/childRegions), country, appellation
- [x] `Grape.swift` - Grape variety with color, static lists of common red/white grapes
- [x] `TastingNote.swift` - Rating (1-100), appearance/nose/palate/finish, pairings, occasion
- [x] `CellarEntry.swift` - Quantity, storage (condition + location + notes), purchase info (multi-currency), drinking window
- [x] `LabelImage.swift` - Full-res + compressed image data, label type, bounding box
- [x] `UserPreferences.swift` - Base currency, temp unit, subscription status, free scans remaining

#### Enums (All Complete)
- [x] `WineColor.swift` - Red, white, rosé, sparkling, orange, fortified, dessert
- [x] `WineSubStyle.swift` - Hierarchical sub-styles with parent color relationships
- [x] `GrapeColor.swift` - Red or white grape classification
- [x] `StorageCondition.swift` - Wine fridge, cellar, cooler, room temp, other
- [x] `LabelType.swift` - Front or back label
- [x] `ScanSource.swift` - Manual, camera, or photo library
- [x] `SubscriptionStatus.swift` - Free, payAsYouGo, unlimited
- [x] `TemperatureUnit.swift` - Celsius/Fahrenheit with conversion methods

#### Services (Complete)
- [x] `WineRepository.swift` - CRUD operations for Wine, Producer, Region, Grape, UserPreferences
- [x] `CurrencyService.swift` - Currency conversion with base currency support, fallback rates
- [x] `CurrencyFormatter.swift` - Formatting helpers for currency display
- [x] `WineStyleDetector.swift` - Auto-detect wine color and sub-style from grapes, region, name
- [x] `WineLabelScanner.swift` - Vision OCR text recognition with enhanced parsing
- [x] `CameraService.swift` - Camera utilities (from earlier)

#### Views (Complete)
- [x] `MainTabView.swift` - 4 tabs: Cellar, Scan, Discover, Profile
- [x] `CellarView.swift` - Wine list with search, filter by color, sort options, bottle count
- [x] `WineDetailView.swift` - Full wine profile with header, details, cellar section, tasting notes
- [x] `AddWineView.swift` - Manual wine entry with all fields, scanner integration
- [x] `EditWineView.swift` - Edit existing wine properties
- [x] `AddTastingNoteView.swift` - Add tasting notes with star/100-point rating
- [x] `SettingsView.swift` - Currency, rating style, temperature preferences
- [x] `StatsView.swift` - Collection statistics

#### Tests (Complete)
- [x] `CuviaTests.swift` - Comprehensive unit tests using Swift Testing framework
  - Wine model tests (initialization, display name, color/subStyle changes, quantity, markModified)
  - Wine color tests (display names, sub-styles, Codable)
  - Wine sub-style tests (parent colors, display names, descriptions)
  - CellarEntry tests (initialization, add/remove bottles, total value, drinking window)
  - UserPreferences tests (initialization, scan logic, subscription management)
  - Grape tests (initialization, common grape lists)
  - Temperature unit tests (conversions)
  - Storage condition tests (display names, Codable)
  - Currency service tests (initialization, conversion, rates)
  - Currency formatter tests (formatting, ranges, compact numbers)
  - **WineStyleDetector tests** (grape detection, region detection, sub-style inference)
  - **ParsedWineInfo tests** (minimal info detection, summary generation)

### Remaining Tasks

- [ ] **Add files to Xcode project** - Files exist on disk but need to be connected to Xcode targets
- [ ] **Build and fix compile errors** - Verify all code compiles correctly
- [ ] **Run unit tests** - Validate all logic with Swift Testing

---

## How to Add Files to Xcode

1. Open `Cuvia.xcodeproj` in Xcode
2. In Project Navigator, right-click on "Cuvia" folder
3. Select "Add Files to Cuvia..."
4. Navigate to `/Cuvia/Cuvia/` and select:
   - `Models/` folder (includes `Enums/` subfolder)
   - `Services/` folder (includes `Currency/` subfolder)
   - `Views/` folder
5. Ensure settings:
   - ☐ Copy items if needed (UNCHECK - files already in place)
   - ◉ Create groups (SELECT)
   - ☑ Cuvia target (CHECK)
6. For tests, right-click on "CuviaTests" folder and add `CuviaTests.swift`
7. Build with `Cmd+B`
8. Run tests with `Cmd+U`

---

## Phase 2: Camera & Label Scanning

### Status: 🔴 Not Started

### Planned Tasks
- [ ] AVFoundation camera integration
- [ ] Auto-capture when label detected
- [ ] Multi-photo support (front + back labels)
- [ ] Photo library picker integration
- [ ] Image compression for CloudKit sync

---

## Phase 3: On-Device AI

### Status: 🔴 Not Started

### Planned Tasks
- [ ] Apple Foundation Models integration
- [ ] Vision OCR text extraction
- [ ] LLM label parsing prompts
- [ ] Fallback API to Vercel backend
- [ ] Perplexity Sonar for web enrichment

---

## Phase 4: Cellar Management & Memory

### Status: 🔴 Not Started

### Planned Tasks
- [ ] Drinking window notifications
- [ ] Wine recommendations
- [ ] Collection insights
- [ ] Memory/history features

---

## Phase 5: CloudKit Sync

### Status: 🔴 Not Started

### Planned Tasks
- [ ] SwiftData + CloudKit automatic sync
- [ ] Conflict resolution
- [ ] Image sync optimization

---

## Phase 6: Monetization

### Status: 🔴 Not Started

### Planned Tasks
- [ ] StoreKit 2 integration
- [ ] Free scan counter
- [ ] Pay-as-you-go scan packs
- [ ] Unlimited subscription
- [ ] Sign in with Apple (for subscription management)

---

## Phase 7: Polish

### Status: 🔴 Not Started

### Planned Tasks
- [ ] Onboarding flow
- [ ] Empty states
- [ ] Error handling
- [ ] Accessibility
- [ ] Performance optimization
- [ ] App Store assets

---

## File Structure

```
Cuvia/
├── IMPLEMENTATION_PLAN.md          # Full roadmap
├── PROGRESS.md                     # This file
├── Cuvia/
│   ├── CuviaApp.swift
│   ├── Models/
│   │   ├── Wine.swift
│   │   ├── Producer.swift
│   │   ├── Region.swift
│   │   ├── Grape.swift
│   │   ├── TastingNote.swift
│   │   ├── CellarEntry.swift
│   │   ├── LabelImage.swift
│   │   ├── UserPreferences.swift
│   │   └── Enums/
│   │       ├── WineColor.swift
│   │       ├── WineSubStyle.swift
│   │       ├── GrapeColor.swift
│   │       ├── StorageCondition.swift
│   │       ├── LabelType.swift
│   │       ├── ScanSource.swift
│   │       ├── SubscriptionStatus.swift
│   │       └── TemperatureUnit.swift
│   ├── Services/
│   │   ├── WineRepository.swift
│   │   ├── WineLabelScanner.swift
│   │   ├── WineStyleDetector.swift      # NEW - Auto-detect wine styles
│   │   ├── CameraService.swift
│   │   └── Currency/
│   │       ├── CurrencyService.swift    # NEW - Currency conversion
│   │       └── CurrencyFormatter.swift  # NEW - Currency formatting
│   └── Views/
│       ├── MainTabView.swift
│       ├── CellarView.swift
│       ├── WineDetailView.swift
│       ├── AddWineView.swift
│       ├── EditWineView.swift
│       ├── AddTastingNoteView.swift
│       ├── ScannerView.swift
│       ├── SettingsView.swift
│       └── StatsView.swift
├── CuviaTests/
│   └── CuviaTests.swift            # Unit tests (Swift Testing) - UPDATED
└── CuviaUITests/
    ├── CuviaUITests.swift
    └── CuviaUITestsLaunchTests.swift
```

---

## Key User Requirements

1. **Sub-styles**: Auto-detect from grape+region, allow manual adjustment, user-extensible
2. **Multi-currency**: Store original currency, convert to base for display
3. **Storage conditions**: Quick-picks + free text (AI will understand)
4. **Label images**: Save high-res for future 3D visualizer, compress for sync
5. **Scanning**: Auto-capture when label detected, prompt for back label
6. **AI**: Vision OCR + LLM parsing (not custom trained model)
7. **iCloud sync**: Works for free users without Sign in with Apple
8. **API costs**: Developer pays for fallback API (built into premium)

---

## Next Steps

### Immediate (You)
1. **Open Xcode** and add files to project (see instructions above)
2. **Build** (`Cmd+B`) and fix any compile errors
3. **Run tests** (`Cmd+U`) to validate logic

### After Xcode Integration
1. Begin **Phase 2: Camera & Label Scanning**
   - AVFoundation camera integration
   - Auto-capture when label detected
   - Multi-photo support (front + back labels)
2. Begin **Phase 3: On-Device AI**
   - Apple Foundation Models integration
   - LLM label parsing prompts
