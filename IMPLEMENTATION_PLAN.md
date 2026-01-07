# Cuvia — Implementation Plan

> **Generated:** January 7, 2026  
> **Status:** Phase 1 - Foundation  
> **Target:** iOS 18.4+

---

## Overview

Cuvia is a native iOS application that helps users understand, remember, and explore wine effortlessly using on-device artificial intelligence.

### Core Features
- **AI Bottle Scanning** — Scan wine labels with camera, extract structured data
- **Intelligent Wine Profiles** — Contextual information, not generic
- **Personal Wine Cellar** — Track inventory, purchases, storage
- **Memory & History** — Learn preferences over time
- **On-Device Intelligence** — Privacy-first, with optional API fallback
- **Smart Insights** — AI-powered summaries and recommendations

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              CUVIA iOS APP                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │   Cellar    │  │    Scan     │  │   Discover  │  │   Profile   │        │
│  │    Tab      │  │    Tab      │  │    Tab      │  │    Tab      │        │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘        │
│         │                │                │                │               │
│  ┌──────┴────────────────┴────────────────┴────────────────┴──────┐        │
│  │                        VIEW LAYER (SwiftUI)                     │        │
│  └─────────────────────────────┬───────────────────────────────────┘        │
│                                │                                            │
│  ┌─────────────────────────────┴───────────────────────────────────┐        │
│  │                     VIEW MODELS (Observable)                     │        │
│  └─────────────────────────────┬───────────────────────────────────┘        │
│                                │                                            │
│  ┌─────────────┬───────────────┼───────────────┬─────────────┐             │
│  │  Scanner    │   AI Intel    │   Wine Repo   │  Sync Svc   │             │
│  │  Service    │   Service     │   Service     │  Service    │             │
│  └──────┬──────┴───────┬───────┴───────┬───────┴──────┬──────┘             │
│         │              │               │              │                     │
│  ┌──────┴──────┐ ┌─────┴─────┐  ┌──────┴──────┐ ┌─────┴─────┐              │
│  │ AVFoundation│ │ Foundation│  │  SwiftData  │ │ CloudKit  │              │
│  │ + Vision    │ │  Models   │  │             │ │           │              │
│  └─────────────┘ └─────┬─────┘  └─────────────┘ └───────────┘              │
│                        │                                                    │
│                   ┌────┴────┐                                               │
│                   │ Fallback│                                               │
│                   │ API Svc │                                               │
│                   └────┬────┘                                               │
│                        │                                                    │
└────────────────────────┼────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                           CUVIA BACKEND (Vercel)                            │
├─────────────────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                         │
│  │  Auth API   │  │  AI Proxy   │  │  Usage/     │                         │
│  │  (Sign in   │  │  (OpenAI/   │  │  Billing    │                         │
│  │   Apple)    │  │  Perplexity)│  │  Tracking   │                         │
│  └─────────────┘  └─────────────┘  └─────────────┘                         │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Technical Decisions

| Decision | Choice |
|----------|--------|
| **Minimum iOS** | iOS 18.4+ (for Foundation Models) |
| **UI Framework** | SwiftUI |
| **Data Persistence** | SwiftData + CloudKit |
| **On-Device AI** | Apple Foundation Models |
| **AI Fallback** | OpenAI Vision / Perplexity Sonar via backend |
| **Backend** | Vercel Edge Functions |
| **Payments** | Native StoreKit 2 |
| **Auth** | Sign in with Apple (optional, only for subscriptions) |
| **Sync** | CloudKit (automatic with iCloud account) |

---

## Data Models

### Wine

```swift
@Model
class Wine {
    var id: UUID
    var name: String
    var vintage: Int?
    var alcoholContent: Double?
    
    // Relationships
    var producer: Producer?
    var region: Region?
    var grapes: [Grape]
    var tastingNotes: [TastingNote]
    var cellarEntry: CellarEntry?
    
    // Style (hierarchical)
    var color: WineColor
    var subStyle: WineSubStyle?
    var customSubStyle: String?  // User-extensible
    
    // Images (for 3D visualizer)
    var labelImages: [LabelImage]
    
    // Metadata
    var dateAdded: Date
    var isFavorite: Bool
    var scanSource: ScanSource  // .manual, .camera, .photoLibrary
}
```

### WineColor

```swift
enum WineColor: String, Codable, CaseIterable {
    case red
    case white
    case rose
    case sparkling
    case orange
    case fortified
    case dessert
}
```

### WineSubStyle

```swift
enum WineSubStyle: String, Codable, CaseIterable {
    // Red
    case lightRed
    case mediumRed
    case fullBodiedRed
    case fortifiedRed
    
    // White
    case lightCrispWhite
    case aromaticWhite
    case fullBodiedWhite
    case dessertWhite
    
    // Rosé
    case paleRose
    case darkRose
    
    // Sparkling
    case champagne
    case cremant
    case prosecco
    case cava
    case petNat
    case sparklingOther
    
    // Orange
    case skinContact
    
    // Fortified
    case sherry
    case port
    case madeira
    case vermouth
    
    // Dessert
    case lateHarvest
    case nobleRot
    case iceWine
    case vinSanto
    
    // User-defined
    case custom
}
```

### Producer

```swift
@Model
class Producer {
    var id: UUID
    var name: String
    var country: String?
    var website: URL?
    var wines: [Wine]
}
```

### Region

```swift
@Model
class Region {
    var id: UUID
    var name: String
    var country: String
    var parentRegion: Region?
    var childRegions: [Region]
    var wines: [Wine]
}
```

### Grape

```swift
@Model
class Grape {
    var id: UUID
    var name: String
    var color: GrapeColor
    var wines: [Wine]
}

enum GrapeColor: String, Codable {
    case red
    case white
}
```

### TastingNote

```swift
@Model
class TastingNote {
    var id: UUID
    var date: Date
    var rating: Int  // 1-100
    var appearance: String?
    var nose: String?
    var palate: String?
    var finish: String?
    var overallNotes: String?
    var wine: Wine?
}
```

### CellarEntry

```swift
@Model
class CellarEntry {
    var id: UUID
    var quantity: Int
    
    // Storage
    var storageLocation: String?
    var storageCondition: StorageCondition
    var storageNotes: String?
    
    // Purchase
    var purchaseDate: Date?
    var purchaseAmount: Decimal?
    var purchaseCurrency: String  // ISO 4217
    
    // Drinking window
    var drinkFrom: Int?
    var drinkUntil: Int?
    
    var wine: Wine?
}

enum StorageCondition: String, Codable, CaseIterable {
    case wineFridge = "Wine Fridge"
    case cellar = "Cellar"
    case cooler = "Wine Cooler"
    case roomTemperature = "Room Temperature"
    case other = "Other"
}
```

### LabelImage

```swift
@Model
class LabelImage {
    var id: UUID
    var imageData: Data
    var compressedImageData: Data?
    var labelType: LabelType
    var boundingBox: CGRect?
    var capturedAt: Date
    var wine: Wine?
}

enum LabelType: String, Codable {
    case front
    case back
}
```

### UserPreferences

```swift
@Model
class UserPreferences {
    var id: UUID
    var baseCurrency: String  // ISO 4217, default "EUR"
    var temperatureUnit: TemperatureUnit
    var hasCompletedOnboarding: Bool
    var freeScansRemaining: Int  // Starts at 5
    var subscriptionStatus: SubscriptionStatus
}

enum SubscriptionStatus: String, Codable {
    case free
    case payAsYouGo
    case unlimited
}

enum TemperatureUnit: String, Codable {
    case celsius
    case fahrenheit
}
```

---

## Project Structure

```
Cuvia/
├── CuviaApp.swift
├── Info.plist
├── Cuvia.entitlements
│
├── Models/
│   ├── Wine.swift
│   ├── Producer.swift
│   ├── Region.swift
│   ├── Grape.swift
│   ├── TastingNote.swift
│   ├── CellarEntry.swift
│   ├── LabelImage.swift
│   ├── UserPreferences.swift
│   └── Enums/
│       ├── WineColor.swift
│       ├── WineSubStyle.swift
│       ├── GrapeColor.swift
│       ├── StorageCondition.swift
│       ├── LabelType.swift
│       ├── ScanSource.swift
│       ├── SubscriptionStatus.swift
│       └── TemperatureUnit.swift
│
├── Services/
│   ├── Scanner/
│   │   ├── CameraService.swift
│   │   ├── LabelDetectionService.swift
│   │   └── TextRecognitionService.swift
│   │
│   ├── AI/
│   │   ├── WineIntelligenceService.swift
│   │   ├── OnDeviceAIService.swift
│   │   ├── FallbackAPIService.swift
│   │   └── Prompts/
│   │       ├── LabelParsingPrompt.swift
│   │       ├── WineSummaryPrompt.swift
│   │       └── SubStyleDetectionPrompt.swift
│   │
│   ├── Data/
│   │   ├── WineRepository.swift
│   │   ├── SyncService.swift
│   │   └── ImageCompressionService.swift
│   │
│   ├── Currency/
│   │   ├── CurrencyService.swift
│   │   └── CurrencyFormatter.swift
│   │
│   └── Backend/
│       ├── APIClient.swift
│       ├── AuthService.swift
│       └── UsageTrackingService.swift
│
├── ViewModels/
│   ├── CellarViewModel.swift
│   ├── ScannerViewModel.swift
│   ├── WineDetailViewModel.swift
│   ├── DiscoverViewModel.swift
│   └── ProfileViewModel.swift
│
├── Views/
│   ├── MainTabView.swift
│   │
│   ├── Cellar/
│   │   ├── CellarView.swift
│   │   ├── CellarDashboardView.swift
│   │   ├── WineRowView.swift
│   │   └── FilterSortSheet.swift
│   │
│   ├── Scanner/
│   │   ├── ScannerView.swift
│   │   ├── CameraPreviewView.swift
│   │   ├── LabelOverlayView.swift
│   │   ├── ScanConfirmationView.swift
│   │   └── BackLabelPromptView.swift
│   │
│   ├── Wine/
│   │   ├── WineDetailView.swift
│   │   ├── WineEditView.swift
│   │   ├── AddWineManualView.swift
│   │   ├── TastingNoteView.swift
│   │   ├── AddTastingNoteView.swift
│   │   └── SubStylePickerView.swift
│   │
│   ├── Discover/
│   │   ├── DiscoverView.swift
│   │   ├── InsightCardView.swift
│   │   └── SimilarWinesView.swift
│   │
│   ├── Profile/
│   │   ├── ProfileView.swift
│   │   ├── SettingsView.swift
│   │   ├── SubscriptionView.swift
│   │   ├── CurrencyPickerView.swift
│   │   └── ExportView.swift
│   │
│   ├── Onboarding/
│   │   ├── OnboardingView.swift
│   │   └── OnboardingPageView.swift
│   │
│   └── Components/
│       ├── WineColorBadge.swift
│       ├── RatingView.swift
│       ├── PriceView.swift
│       └── SyncStatusView.swift
│
├── Utilities/
│   ├── Extensions/
│   │   ├── Date+Extensions.swift
│   │   ├── Decimal+Currency.swift
│   │   └── Image+Compression.swift
│   └── Constants.swift
│
└── Resources/
    ├── Assets.xcassets/
    └── Localizable.strings
```

---

## Freemium Model

| Tier | Scans | Price | Features |
|------|-------|-------|----------|
| **Free** | 5 lifetime | $0 | Full app, 5 scans, manual entry unlimited |
| **Pay-as-you-go** | Per scan | $0.50/scan | Scan packs: 10 for $4, 25 for $8 |
| **Unlimited** | Unlimited | $4.99/month or $39.99/year | Unlimited scans, priority AI, export |

### Implementation
- StoreKit 2 for subscription management
- Track `freeScansRemaining` locally + sync with backend
- Show paywall when free scans exhausted
- Anonymous users can still use iCloud sync

---

## Backend API (Vercel)

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/auth/apple` | POST | Sign in with Apple token exchange |
| `/api/ai/parse-label` | POST | OpenAI/Perplexity fallback for label parsing |
| `/api/ai/enrich` | POST | Web search enrichment (Perplexity Sonar) |
| `/api/usage` | GET | Get user's scan count / subscription status |
| `/api/usage/scan` | POST | Record a scan (for billing) |

---

## Implementation Phases

### Phase 1: Foundation (Week 1-2)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 1.1 | Create all SwiftData models | High | 🔲 |
| 1.2 | Setup model relationships | High | 🔲 |
| 1.3 | Implement WineRepository CRUD | High | 🔲 |
| 1.4 | Create MainTabView navigation | High | 🔲 |
| 1.5 | Build CellarView with list/search | High | 🔲 |
| 1.6 | Build WineDetailView | High | 🔲 |
| 1.7 | Build AddWineManualView | Medium | 🔲 |
| 1.8 | Implement sub-style auto-detection | Medium | 🔲 |
| 1.9 | Currency service + formatting | Medium | 🔲 |
| 1.10 | Basic Settings with currency picker | Low | 🔲 |

**Deliverable:** App with manual wine entry, cellar list, and wine details.

---

### Phase 2: Camera & Scanning (Week 3-5)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 2.1 | CameraService with AVFoundation | High | 🔲 |
| 2.2 | CameraPreviewView (UIViewRepresentable) | High | 🔲 |
| 2.3 | LabelDetectionService (Vision) | High | 🔲 |
| 2.4 | LabelOverlayView (bounding box UI) | High | 🔲 |
| 2.5 | Auto-capture logic | High | 🔲 |
| 2.6 | TextRecognitionService (Vision OCR) | High | 🔲 |
| 2.7 | High-res image capture + storage | High | 🔲 |
| 2.8 | Back label prompt flow | Medium | 🔲 |
| 2.9 | ImageCompressionService for sync | Medium | 🔲 |
| 2.10 | Photo library picker integration | Medium | 🔲 |
| 2.11 | ScanConfirmationView | High | 🔲 |
| 2.12 | Scan → Wine creation flow | High | 🔲 |

**Deliverable:** Working camera scanning with image capture.

---

### Phase 3: On-Device AI (Week 6-9)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 3.1 | OnDeviceAIService with Foundation Models | High | 🔲 |
| 3.2 | Label parsing prompt engineering | High | 🔲 |
| 3.3 | Integrate AI parsing into scan flow | High | 🔲 |
| 3.4 | Backend API setup (Vercel) | High | 🔲 |
| 3.5 | FallbackAPIService (OpenAI Vision) | High | 🔲 |
| 3.6 | AI availability detection + fallback | High | 🔲 |
| 3.7 | Perplexity Sonar integration | Medium | 🔲 |
| 3.8 | Wine summary generation | Medium | 🔲 |
| 3.9 | Sub-style auto-detection via AI | Medium | 🔲 |
| 3.10 | Preference analysis | Medium | 🔲 |
| 3.11 | Similar wines in cellar | Medium | 🔲 |
| 3.12 | Insights feed (Discover tab) | Medium | 🔲 |

**Deliverable:** Full AI-powered scanning and insights.

---

### Phase 4: Cellar & Memory (Week 10-11)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 4.1 | CellarDashboardView with stats | High | 🔲 |
| 4.2 | Inventory tracking | High | 🔲 |
| 4.3 | Storage conditions UI | Medium | 🔲 |
| 4.4 | Drink window display + predictions | Medium | 🔲 |
| 4.5 | Tasting notes CRUD | High | 🔲 |
| 4.6 | History timeline view | Medium | 🔲 |
| 4.7 | Taste profile visualization | Low | 🔲 |
| 4.8 | Charts (spending, regions) | Low | 🔲 |

**Deliverable:** Complete cellar management.

---

### Phase 5: CloudKit & Sync (Week 12-13)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 5.1 | Configure SwiftData + CloudKit | High | 🔲 |
| 5.2 | Image sync (compressed only) | High | 🔲 |
| 5.3 | Sync status indicator | Medium | 🔲 |
| 5.4 | Conflict resolution | Medium | 🔲 |
| 5.5 | Offline mode verification | High | 🔲 |
| 5.6 | Export (JSON/CSV) | Low | 🔲 |

**Deliverable:** Cross-device sync working.

---

### Phase 6: Monetization (Week 14)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 6.1 | StoreKit 2 integration | High | 🔲 |
| 6.2 | Subscription products setup | High | 🔲 |
| 6.3 | SubscriptionView paywall UI | High | 🔲 |
| 6.4 | Usage tracking service | High | 🔲 |
| 6.5 | Free scan limit enforcement | High | 🔲 |
| 6.6 | Restore purchases flow | Medium | 🔲 |

**Deliverable:** Freemium model working end-to-end.

---

### Phase 7: Polish (Week 15-16)

| # | Task | Priority | Status |
|---|------|----------|--------|
| 7.1 | Onboarding flow | High | 🔲 |
| 7.2 | Haptics + animations | Medium | 🔲 |
| 7.3 | Dark mode polish | Medium | 🔲 |
| 7.4 | Accessibility | High | 🔲 |
| 7.5 | Error handling + empty states | High | 🔲 |
| 7.6 | App Store assets | High | 🔲 |
| 7.7 | TestFlight beta | High | 🔲 |
| 7.8 | Bug fixes from beta | High | 🔲 |

**Deliverable:** App Store ready.

---

## Timeline Summary

| Phase | Duration |
|-------|----------|
| Phase 1: Foundation | 2 weeks |
| Phase 2: Scanning | 2.5 weeks |
| Phase 3: AI | 3.5 weeks |
| Phase 4: Cellar | 2 weeks |
| Phase 5: Sync | 1.5 weeks |
| Phase 6: Monetization | 1 week |
| Phase 7: Polish | 2 weeks |
| **Total** | **~14.5 weeks (~3.5 months)** |

---

## Future Enhancements (Post-Launch)

- Wine API Integration (Vivino, Wine-Searcher)
- Barcode Scanning (UPC/EAN)
- Social Sharing
- Apple Watch App
- Siri Shortcuts
- Live Activities
- AR Label View
- 3D Bottle Visualizer (using captured label images)
