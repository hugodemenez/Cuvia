//
//  Region.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// A wine region with hierarchical support (e.g., Margaux → Médoc → Bordeaux → France)
@Model
final class Region {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Basic Information
    
    var name: String = ""
    var country: String = ""
    var appellation: String?
    var notes: String?
    
    // MARK: - Hierarchical Relationships
    
    @Relationship(deleteRule: .nullify, inverse: \Region.childRegions)
    var parentRegion: Region?
    
    var childRegions: [Region] = []
    
    // MARK: - Wine Relationships
    
    var wines: [Wine] = []
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        name: String,
        country: String,
        appellation: String? = nil,
        notes: String? = nil,
        parentRegion: Region? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.country = country
        self.appellation = appellation
        self.notes = notes
        self.parentRegion = parentRegion
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Full name including parent region or country
    var fullName: String {
        if let parent = parentRegion {
            return "\(name), \(parent.name)"
        }
        return "\(name), \(country)"
    }
    
    /// Complete hierarchy path
    var hierarchyPath: [Region] {
        var path: [Region] = [self]
        var current = self
        while let parent = current.parentRegion {
            path.insert(parent, at: 0)
            current = parent
        }
        return path
    }
    
    /// Display string for the full hierarchy
    var hierarchyDisplayString: String {
        hierarchyPath.map { $0.name }.joined(separator: " → ")
    }
    
    /// Number of wines from this region in the collection
    var wineCount: Int {
        wines.count
    }
    
    /// Total bottles from this region in cellar
    var totalBottles: Int {
        wines.reduce(0) { $0 + $1.quantity }
    }
}
