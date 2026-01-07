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

### Status: 🟢 Complete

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
- [x] `CameraService.swift` - Basic camera utilities

#### Views (Complete)
- [x] `MainTabView.swift` - 4 tabs: Cellar, Scan, Discover, Profile
- [x] `CellarView.swift` - Wine list with search, filter by color, sort options, bottle count
- [x] `WineDetailView.swift` - Full wine profile with header, details, cellar section, tasting notes
- [x] `AddWineView.swift` - Manual wine entry with all fields, scanner integration
- [x] `EditWineView.swift` - Edit existing wine properties
- [x] `AddTastingNoteView.swift` - Add tasting notes with star/100-point rating
- [x] `SettingsView.swift` - Currency, rating style, temperature preferences
- [x] `StatsView.swift` - Collection statistics

---

## Phase 2: Camera & Label Scanning

### Status: 🟢 Complete

### Completed Tasks

#### Services (Complete)
- [x] `CameraService.swift` - **ENHANCED** - Full AVFoundation integration with:
  - Live camera preview via session property
  - Video frame output for real-time analysis
  - High-resolution photo capture with HEVC support
  - Flash mode control (auto/off)
  - Focus and exposure point control
  - Torch (flashlight) toggle
  - Cleanup and session lifecycle management

- [x] `LabelDetectionService.swift` - **NEW** - Vision framework label detection:
  - Rectangle detection for label bounds
  - Text region detection to confirm label presence
  - Stability tracking (15 frames for stable detection)
  - Normalized bounding box output (Vision coordinates)
  - Frame-by-frame analysis from camera feed
  - Auto-capture trigger when label is stable

- [x] `ImageCompressionService.swift` - **NEW** - Image compression for CloudKit sync:
  - Target 500KB for CloudKit sync (under 1MB limit)
  - Progressive quality reduction to hit target
  - Thumbnail generation (300px)
  - Full resolution JPEG for local storage
  - Resize with aspect ratio preservation
  - Crop to normalized rect (Vision coordinates)
  - Compression statistics reporting

#### Views (Complete)
- [x] `CameraPreviewView.swift` - **NEW** - UIViewRepresentable for AVFoundation:
  - Wraps AVCaptureVideoPreviewLayer
  - Automatic layout on bounds change
  - Preview with `.resizeAspectFill` gravity

- [x] `LabelOverlayView.swift` - **NEW** - Bounding box overlay UI:
  - Dimmed mask with label cutout
  - Animated corner markers (white → green when stable)
  - Scanning line animation during detection
  - "Ready to capture" indicator when stable
  - Viewfinder guide when no detection
  - Vision to SwiftUI coordinate conversion

- [x] `ScanConfirmationView.swift` - **NEW** - Review parsed info:
  - Image preview of captured label
  - Parsed information display (name, vintage, producer, region, grapes, alcohol)
  - Wine style badge (color + sub-style)
  - Action buttons: Add to Cellar, Scan Back Label, Retake
  - Handles case when minimal info detected

- [x] `BackLabelPromptView.swift` - **NEW** - Prompt for back label:
  - Front label thumbnail with checkmark
  - Animated camera icon
  - Explanation of back label benefits
  - Scan Back Label / Skip buttons

- [x] `ScannerView.swift` - **REWRITTEN** - Full camera scanning flow:
  - State machine: initializing → scanning → processing → backLabelPrompt → confirmation
  - Camera authorization handling
  - Live preview with label detection overlay
  - Auto-capture when label stable for ~0.5 seconds
  - Manual capture button (turns green when ready)
  - Flash toggle
  - Photo library picker integration
  - Front + back label flow with info merging
  - Error states with retry

#### Tests (Complete)
- [x] ImageCompressionService tests (compression stats, formatting, constants)
- [x] ScannerState tests (equality)
- [x] LabelDetectionService tests (initial state, reset)
- [x] CameraError tests (descriptions, recovery suggestions)

---

## How to Add Phase 2 Files to Xcode

1. Open `Cuvia.xcodeproj` in Xcode
2. In Project Navigator, right-click on "Cuvia/Services" folder
3. Select "Add Files to Cuvia..."
4. Navigate to `/Cuvia/Cuvia/Services/Scanner/` and select:
   - `LabelDetectionService.swift`
   - `ImageCompressionService.swift`
5. Right-click on "Cuvia/Views" folder
6. Create a new group called "Scanner"
7. Add files from `/Cuvia/Cuvia/Views/Scanner/`:
   - `CameraPreviewView.swift`
   - `LabelOverlayView.swift`
   - `ScanConfirmationView.swift`
   - `BackLabelPromptView.swift`
8. Update `ScannerView.swift` (already in Views folder)
9. Update `CameraService.swift` (already in Services folder)
10. Build with `Cmd+B`
11. Run tests with `Cmd+U`

---

## Phase 3: On-Device AI

### Status: 🔴 Not Started

### Planned Tasks
- [ ] Apple Foundation Models integration
- [ ] LLM label parsing prompts (structured extraction)
- [ ] Wine enrichment prompts (grape info, pairing suggestions)
- [ ] Fallback API to Vercel backend
- [ ] Perplexity Sonar for web enrichment (ratings, reviews)

---

## Phase 4: Cellar Management & Memory

### Status: 🔴 Not Started

### Planned Tasks
- [ ] Drinking window notifications
- [ ] Wine recommendations based on preferences
- [ ] Collection insights (stats, trends)
- [ ] Memory/history features (when/where you drank it)

---

## Phase 5: CloudKit Sync

### Status: 🔴 Not Started

### Planned Tasks
- [ ] SwiftData + CloudKit automatic sync
- [ ] Conflict resolution
- [ ] Image sync optimization (compressed only)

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
│   │   ├── WineStyleDetector.swift
│   │   ├── CameraService.swift              # ENHANCED in Phase 2
│   │   ├── Currency/
│   │   │   ├── CurrencyService.swift
│   │   │   └── CurrencyFormatter.swift
│   │   └── Scanner/                          # NEW in Phase 2
│   │       ├── LabelDetectionService.swift
│   │       └── ImageCompressionService.swift
│   └── Views/
│       ├── MainTabView.swift
│       ├── CellarView.swift
│       ├── WineDetailView.swift
│       ├── AddWineView.swift
│       ├── EditWineView.swift
│       ├── AddTastingNoteView.swift
│       ├── ScannerView.swift                 # REWRITTEN in Phase 2
│       ├── SettingsView.swift
│       ├── StatsView.swift
│       └── Scanner/                          # NEW in Phase 2
│           ├── CameraPreviewView.swift
│           ├── LabelOverlayView.swift
│           ├── ScanConfirmationView.swift
│           └── BackLabelPromptView.swift
├── CuviaTests/
│   └── CuviaTests.swift                      # UPDATED with Phase 2 tests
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

## Phase 2 Scanner Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     SCANNER STATE MACHINE                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐                                            │
│  │ initializing│──── check auth ────┐                       │
│  └─────────────┘                    │                       │
│         │                           ▼                       │
│         │ authorized        ┌──────────────┐                │
│         │                   │ notAuthorized│                │
│         ▼                   └──────────────┘                │
│  ┌─────────────┐                                            │
│  │  scanning   │◄─────── retake ──────────────┐             │
│  └─────────────┘                              │             │
│         │                                     │             │
│         │ capture (auto or manual)            │             │
│         ▼                                     │             │
│  ┌─────────────┐                              │             │
│  │ processing  │                              │             │
│  └─────────────┘                              │             │
│         │                                     │             │
│         │ front label done                    │             │
│         ▼                                     │             │
│  ┌───────────────┐                            │             │
│  │backLabelPrompt│                            │             │
│  └───────────────┘                            │             │
│         │                                     │             │
│    ┌────┴────┐                                │             │
│    │         │                                │             │
│  scan      skip                               │             │
│  back        │                                │             │
│    │         ▼                                │             │
│    │  ┌─────────────┐                         │             │
│    │  │confirmation │─────────────────────────┘             │
│    │  └─────────────┘                                       │
│    │         │                                              │
│    │       confirm                                          │
│    │         ▼                                              │
│    │  ┌─────────────┐                                       │
│    └──│  scanning   │  (for back label)                     │
│       └─────────────┘                                       │
│              │                                              │
│            capture                                          │
│              ▼                                              │
│       ┌─────────────┐                                       │
│       │confirmation │───── confirm ────► onScanComplete     │
│       └─────────────┘                                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Next Steps

### Immediate (You)
1. **Open Xcode** and add Phase 2 files to project (see instructions above)
2. **Build** (`Cmd+B`) and fix any compile errors
3. **Run tests** (`Cmd+U`) to validate logic
4. **Test on device** - Camera features require a real device

### After Xcode Integration
1. Begin **Phase 3: On-Device AI**
   - Apple Foundation Models integration
   - LLM prompts for structured label parsing
   - Fallback API setup
