# Design Guidelines

Cuvia follows native iOS design principles with a wine-inspired accent color.

---

## Color System

### Accent Color

- **Burgundy** (`#722F37`) - Primary accent color
- Defined in `Assets.xcassets/AccentColor.colorset`
- Use `Color.accentColor` or `.tint(.accentColor)` throughout the app

### Dark Mode Variant

- **Light Burgundy** (`#8B3A42`) - Slightly lighter for better contrast in dark mode

### System Colors

Use semantic system colors for adaptivity:

```swift
// Text
Color.primary           // Main text
Color.secondary         // Secondary text
Color.tertiary          // Tertiary text

// Backgrounds
Color(.systemBackground)            // Primary background
Color(.secondarySystemBackground)   // Grouped/card backgrounds
Color(.tertiarySystemBackground)    // Nested elements

// Separators
Color(.separator)
Color(.opaqueSeparator)
```

### Wine Color Representations

The app defines 7 wine colors in `WineColor` enum:

- Red, White, Rosé, Sparkling, Orange, Fortified, Dessert

Each has associated display colors for visual representation.

---

## Typography

### System Fonts Only

Use San Francisco (system font) - no custom fonts.

### Text Styles

Use semantic text styles for Dynamic Type support:

```swift
.font(.largeTitle)    // Screen titles
.font(.title)         // Section headers
.font(.title2)        // Subsection headers
.font(.title3)        // Group headers
.font(.headline)      // Emphasized labels
.font(.body)          // Main content
.font(.callout)       // Secondary content
.font(.subheadline)   // Supporting text
.font(.footnote)      // Small annotations
.font(.caption)       // Smallest text
.font(.caption2)      // Very small text
```

### Text Weights

```swift
.fontWeight(.bold)
.fontWeight(.semibold)
.fontWeight(.medium)
.fontWeight(.regular)
```

---

## Components

### Native iOS Styling

Use standard SwiftUI components - no custom component library.

### Primary Containers

```swift
NavigationStack { }     // Navigation hierarchy
TabView { }             // Tab-based navigation
List { }                // Scrollable lists
Form { }                // Settings/input forms
ScrollView { }          // Custom scrollable content
```

### Grouping

```swift
Section {
    // Related content
} header: {
    Text("Section Title")
}
```

### Buttons

```swift
Button("Primary Action") { }
    .buttonStyle(.borderedProminent)

Button("Secondary Action") { }
    .buttonStyle(.bordered)

Button("Tertiary Action") { }
    .buttonStyle(.plain)
```

### Cards/Containers

Use system materials for elevated surfaces:

```swift
.background(.regularMaterial)
.background(.ultraThinMaterial)
.background(.thickMaterial)
```

### Corner Radius

Use system defaults or 12pt for custom cards:

```swift
.clipShape(RoundedRectangle(cornerRadius: 12))
```

---

## Icons

### SF Symbols Only

Use SF Symbols for all icons.

```swift
Image(systemName: "wineglass")
Image(systemName: "camera")
Image(systemName: "plus")
```

### Icon Variants

- **Tab bar**: Filled variants (`.fill`)
- **Toolbar/buttons**: Outlined variants
- **List rows**: Either, based on context

### Icon Sizing

```swift
.font(.title2)          // Large icons
.font(.body)            // Standard icons
.imageScale(.large)     // Relative scaling
```

---

## Layout

### Standard Margins

- Horizontal padding: 16pt (default)
- Vertical spacing: 8pt, 12pt, 16pt (contextual)

```swift
.padding(.horizontal, 16)
.padding(.vertical, 12)
```

### Safe Areas

Respect safe areas unless intentionally ignoring:

```swift
.ignoresSafeArea(.container, edges: .bottom)  // Explicit edge ignoring
```

### Spacing

```swift
VStack(spacing: 12) { }
HStack(spacing: 8) { }
LazyVGrid(columns: columns, spacing: 16) { }
```

---

## Accessibility

### Dynamic Type

Always use semantic text styles (never fixed font sizes).

### Labels

Provide meaningful labels for interactive elements:

```swift
Button { } label: {
    Image(systemName: "plus")
}
.accessibilityLabel("Add wine")
```

### Color Contrast

Ensure sufficient contrast ratios, especially with the burgundy accent.

---

## Animation

### System Animations

Use built-in animations:

```swift
.animation(.default, value: someValue)
.animation(.spring(), value: someValue)
withAnimation { }
```

### Transitions

```swift
.transition(.slide)
.transition(.opacity)
.transition(.move(edge: .bottom))
```
