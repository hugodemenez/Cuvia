//
//  Producer.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// A wine producer/winery/domaine
@Model
final class Producer {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Basic Information
    
    var name: String = ""
    var country: String?
    var website: URL?
    var notes: String?
    
    // MARK: - Relationships
    
    var wines: [Wine] = []
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        name: String,
        country: String? = nil,
        website: URL? = nil,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.country = country
        self.website = website
        self.notes = notes
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Number of wines from this producer in the collection
    var wineCount: Int {
        wines.count
    }
    
    /// Total bottles from this producer in cellar
    var totalBottles: Int {
        wines.reduce(0) { $0 + $1.quantity }
    }
}
