# UIKit Data Passing

A fully runnable iOS app demonstrating four patterns for passing data between UIKit view controllers — forward (list → detail) and backward (detail → list).

Same scenario, four solutions. Tap a pattern in the menu to see it running live.

---

## Run it

```bash
open UIKitDataPassing.xcodeproj
```

Set your signing team in **Signing & Capabilities**, then hit **⌘R**.

Requires Xcode 15+ and iOS 15+.

---

## The scenario

A list shows items fetched from an API. The user taps a row, edits it in a detail screen, taps Save, and the list reflects the update.

This is the most common navigation pattern in iOS apps. The forward pass (list → detail) is straightforward. The backward pass (detail → list) is where most developers reach for the wrong tool.

---

## Patterns

### 1 — Initialiser Injection
`InitialiserInjection/`

The detail controller declares exactly what it needs in its `init`. The compiler enforces this — the controller cannot be created without the data.

```swift
let detail = InitInjectionDetailViewController(item: item) { updatedItem in
    self.items[indexPath.row] = updatedItem
}
```

**Forward:** item passed in `init` — no optionals  
**Backward:** closure passed in `init`  
**Best for:** programmatic navigation where you want compiler safety

---

### 2 — Segue and Delegate
`SegueAndDelegate/`

The classic storyboard pattern. Data is set as an optional property in `prepare(for:)`. The list conforms to a delegate protocol to receive updates.

```swift
// Forward — in prepare(for:)
detail.item     = items[indexPath.row]
detail.delegate = self

// Backward — delegate method
func detailViewController(_ controller: SegueDetailViewController, didSave item: Item) {
    items[indexPath.row] = item
}
```

**Forward:** optional property set in `prepare(for:)`  
**Backward:** delegate protocol  
**Best for:** storyboard-based projects, complex backward relationships

---

### 3 — Property and Closure
`PropertyAndClosure/`

The modern UIKit approach. More lightweight than the delegate pattern — no protocol needed. The callback sits right next to the navigation code.

```swift
detail.item   = items[indexPath.row]
detail.onSave = { [weak self] updatedItem in   // ← [weak self] required
    self?.items[indexPath.row] = updatedItem
}
```

**Forward:** optional property set before pushing  
**Backward:** closure assigned before pushing  
**Best for:** programmatic navigation with simple callbacks

---

### 4 — Coordinator
`Coordinator/`

The coordinator owns all navigation and data. Neither list nor detail controller knows the other exists — they only communicate with the coordinator.

```swift
// List just reports: "row tapped at index"
list.onItemSelected = { [weak self] index in
    self?.showDetail(for: index)
}

// Coordinator bridges list and detail
detail.onSave = { [weak self] updatedItem in
    self?.items[index] = updatedItem
    // tell the list to refresh
}
```

**Forward:** coordinator passes data to detail  
**Backward:** coordinator receives update and refreshes list  
**Best for:** complex flows, multiple screens, when controllers need to be reusable

---

## Decision guide

| Situation | Pattern |
|---|---|
| Programmatic navigation, want compiler safety | Initialiser Injection |
| Storyboard + segues | Segue and Delegate |
| Programmatic navigation, simple callback | Property and Closure |
| Complex flows or multiple screens | Coordinator |

---

## What not to do

**NotificationCenter** between two specific controllers — no type safety, invisible connections, easy to leak observers.

**Singleton shared state** as a shortcut — hidden dependencies, impossible to test, no clear ownership.

**Missing `[weak self]`** in stored closures — the most common UIKit memory leak. Pattern 3 and 4 both store closures as properties. Always use `[weak self]` in those captures.

**Reaching up the navigation stack** from the detail controller — tightly couples detail to list, breaks reuse.

---

## Project structure

```
UIKitDataPassing/
├── App/
│   ├── AppDelegate.swift
│   └── SceneDelegate.swift
├── Model/
│   ├── Item.swift
│   └── ItemCell.swift
├── Menu/
│   └── MenuViewController.swift
├── InitialiserInjection/
│   ├── InitInjectionListViewController.swift
│   └── InitInjectionDetailViewController.swift
├── SegueAndDelegate/
│   ├── DetailViewControllerDelegate.swift
│   ├── SegueListViewController.swift
│   └── SegueDetailViewController.swift
├── PropertyAndClosure/
│   ├── ClosureListViewController.swift
│   └── ClosureDetailViewController.swift
└── Coordinator/
    ├── ItemCoordinator.swift
    ├── CoordinatorListViewController.swift
    └── CoordinatorDetailViewController.swift
```
