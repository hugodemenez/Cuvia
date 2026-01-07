# Coding Standards

Follow these Swift and SwiftUI conventions for Cuvia development.

---

## Best Practices Commitment

- Always use the **latest Swift and SwiftUI best practices**
- Prefer modern APIs (iOS 18.4+ features when beneficial)
- Stay updated with WWDC sessions and Apple documentation
- Refactor legacy patterns when encountered

---

## Modern Swift Patterns

### Concurrency

Use Swift concurrency over completion handlers:

```swift
// Preferred
func fetchWine() async throws -> Wine {
    try await wineService.fetch(id: wineId)
}

// Avoid
func fetchWine(completion: @escaping (Result<Wine, Error>) -> Void) {
    // ...
}
```

### Observable Objects

Use `@Observable` macro (iOS 17+) for observable objects:

```swift
// Preferred
@Observable
class WineStore {
    var wines: [Wine] = []
}

// Avoid
class WineStore: ObservableObject {
    @Published var wines: [Wine] = []
}
```

### SwiftData

Use SwiftData patterns over manual Core Data:

```swift
@Model
final class Wine {
    var name: String
    @Relationship(deleteRule: .cascade)
    var tastingNotes: [TastingNote]?
}
```

---

## File Organization

```
Cuvia/
├── CuviaApp.swift        # App entry point
├── Models/               # SwiftData models
│   └── Enums/           # Enumerations
├── Views/                # SwiftUI views (grouped by feature)
│   ├── Scanner/         # Scanning-related views
│   └── ...
├── Services/             # Business logic and external services
└── Utilities/            # Helpers and extensions

CuviaTests/
└── CuviaTests.swift      # Model and Service tests
```

### One Type Per File

Each file should contain one primary type (class, struct, enum).

Exception: Small related types can be grouped (e.g., an enum and its extension).

---

## Naming Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Views | `*View` | `CellarView.swift` |
| Models | Singular noun | `Wine.swift` |
| Services | `*Service` | `CameraService.swift` |
| Tests | `*Tests` | `WineModelTests` |
| Enums | Singular noun | `WineColor.swift` |
| Protocols | Descriptive | `WineScanning.swift` |
| Extensions | `Type+Feature` | `Wine+Helpers.swift` |

### Variable Naming

```swift
// Use descriptive names
let selectedWine: Wine
let isScanning: Bool
let wineCount: Int

// Avoid abbreviations
let sel: Wine      // Bad
let cnt: Int       // Bad
```

---

## SwiftData Patterns

### Model Definition

```swift
@Model
final class Wine {
    var name: String
    var vintage: Int?
    var color: WineColor
    
    @Relationship(deleteRule: .cascade)
    var tastingNotes: [TastingNote]?
    
    @Relationship(deleteRule: .nullify, inverse: \Producer.wines)
    var producer: Producer?
    
    init(name: String, vintage: Int? = nil, color: WineColor = .red) {
        self.name = name
        self.vintage = vintage
        self.color = color
    }
}
```

### Model Context Access

```swift
struct WineListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var wines: [Wine]
    
    func addWine(_ wine: Wine) {
        modelContext.insert(wine)
    }
    
    func deleteWine(_ wine: Wine) {
        modelContext.delete(wine)
    }
}
```

---

## SwiftUI Patterns

### View Structure

```swift
struct WineDetailView: View {
    // MARK: - Properties
    let wine: Wine
    
    // MARK: - State
    @State private var isEditing = false
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Body
    var body: some View {
        content
            .navigationTitle(wine.name)
            .toolbar { toolbarContent }
    }
    
    // MARK: - Subviews
    private var content: some View {
        ScrollView {
            // ...
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Edit") { isEditing = true }
        }
    }
}
```

### State Management

```swift
@State           // Local view state
@Binding         // Parent-controlled state
@Environment     // Dependency injection
@Query           // SwiftData queries
@Observable      // Observable objects
```

### Extract Subviews

Extract subviews when:

- A section exceeds ~50 lines
- The component is reusable
- It improves readability

```swift
// As a private computed property
private var headerSection: some View {
    VStack { /* ... */ }
}

// As a private function (when parameters needed)
private func wineRow(_ wine: Wine) -> some View {
    HStack { /* ... */ }
}

// As a separate struct (when reusable or complex)
struct WineCard: View {
    let wine: Wine
    var body: some View { /* ... */ }
}
```

### View Modifiers

Create custom modifiers for reusable styling:

```swift
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}
```

---

## Error Handling

### Synchronous Errors

```swift
func validateWine(_ wine: Wine) throws {
    guard !wine.name.isEmpty else {
        throw WineError.emptyName
    }
}
```

### Async Errors

```swift
func scanLabel() async throws -> ParsedWineInfo {
    guard let image = capturedImage else {
        throw ScanError.noImage
    }
    return try await labelScanner.analyze(image)
}
```

### User-Facing Errors

Present errors with alerts:

```swift
@State private var error: Error?
@State private var showingError = false

var body: some View {
    content
        .alert("Error", isPresented: $showingError, presenting: error) { _ in
            Button("OK") { }
        } message: { error in
            Text(error.localizedDescription)
        }
}
```

---

## Documentation

### Public APIs

Document public methods and properties:

```swift
/// Scans a wine label image and extracts information.
/// - Parameter image: The captured label image
/// - Returns: Parsed wine information from the label
/// - Throws: `ScanError` if analysis fails
func scanLabel(_ image: UIImage) async throws -> ParsedWineInfo
```

### MARK Comments

Organize code sections:

```swift
// MARK: - Properties
// MARK: - Initialization
// MARK: - Public Methods
// MARK: - Private Methods
// MARK: - Subviews
```

---

## Code Quality

### Avoid Force Unwrapping

```swift
// Preferred
if let wine = selectedWine {
    showDetail(for: wine)
}

// Or use guard
guard let wine = selectedWine else { return }

// Avoid
showDetail(for: selectedWine!)
```

### Use Early Returns

```swift
func process(_ wine: Wine?) {
    guard let wine else { return }
    guard wine.isValid else { return }
    
    // Main logic here
}
```

### Prefer Immutability

```swift
let wine = Wine(name: "Test")  // Preferred when possible
var mutableWine = Wine(name: "Test")  // Only when mutation needed
```
