// Item.swift
// The shared model used across all patterns.
// A simple struct representing something you'd fetch from an API
// and display in a list — the most common iOS data flow scenario.

import Foundation

struct Item {
    let id: UUID
    var title: String
    var notes: String

    init(id: UUID = UUID(), title: String, notes: String) {
        self.id    = id
        self.title = title
        self.notes = notes
    }
}

extension Item {
    static let samples: [Item] = [
        Item(title: "Design mockups",    notes: "Review the Figma file and leave comments by Friday"),
        Item(title: "API integration",   notes: "Hook up the /users endpoint to the profile screen"),
        Item(title: "Write unit tests",  notes: "Cover the networking layer and the data parser"),
        Item(title: "App icon",          notes: "Export all required sizes from the asset catalogue"),
        Item(title: "Submit for review", notes: "Double-check privacy manifest before uploading"),
    ]
}
