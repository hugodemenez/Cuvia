# Build Rules

## Build Verification

Run a build check **after completing all tasks** in a session (not after every file change).

### Build Command

```bash
xcodebuild -scheme Cuvia -destination 'platform=iOS Simulator,name=iPhone 17' build
```

### When to Run

- After completing all planned tasks
- Before marking a session as complete
- After significant refactoring

### Failure Handling

- Fix all errors before marking tasks complete
- Do not leave the codebase in a broken state

---

## Testing Requirements

### Scope

Write tests for:

- **Models** - All SwiftData models and their computed properties
- **Services** - Business logic and external service integrations

Do NOT write tests for:

- Views (UI testing is out of scope)
- Simple data types without logic

### Test Command

```bash
xcodebuild test -scheme Cuvia -destination 'platform=iOS Simulator,name=iPhone 17'
```

### Test Organization

```
CuviaTests/
├── CuviaTests.swift      # All model and service tests
```

Tests use Swift Testing framework (`import Testing`).

### Naming Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Test Suite | `*Tests` | `WineModelTests` |
| Test Function | Descriptive name | `func wineInitialization()` |

### When to Write Tests

- Include test writing as part of task planning (add to todo items)
- Write tests alongside new Model or Service code
- Update tests when modifying existing Model or Service logic

### Test Structure

```swift
import Testing
import Foundation
@testable import Cuvia

@Suite("Feature Tests")
struct FeatureTests {
    
    @Test("Description of what is being tested")
    func testName() {
        // Arrange
        let sut = SystemUnderTest()
        
        // Act
        let result = sut.doSomething()
        
        // Assert
        #expect(result == expectedValue)
    }
}
```

### Async Tests

```swift
@Test("Async operation")
func asyncTest() async throws {
    let result = try await someAsyncOperation()
    #expect(result != nil)
}
```

### MainActor Tests

For services that require main actor isolation:

```swift
@Test("Service test")
@MainActor
func serviceTest() {
    let service = SomeService()
    // ...
}
```
