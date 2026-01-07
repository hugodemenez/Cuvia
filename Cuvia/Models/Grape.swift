//
//  Grape.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// A grape variety used in wine production
@Model
final class Grape {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Basic Information
    
    var name: String = ""
    
    /// Stored as raw value for SwiftData compatibility
    private var colorRawValue: String = GrapeColor.red.rawValue
    
    /// Grape color (red or white)
    var color: GrapeColor {
        get { GrapeColor(rawValue: colorRawValue) ?? .red }
        set { colorRawValue = newValue.rawValue }
    }
    
    // MARK: - Relationships
    
    var wines: [Wine] = []
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    
    // MARK: - Initialization
    
    init(name: String, color: GrapeColor = .red) {
        self.id = UUID()
        self.name = name
        self.colorRawValue = color.rawValue
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Number of wines using this grape in the collection
    var wineCount: Int {
        wines.count
    }
}

// MARK: - Common Grape Varieties

extension Grape {
    /// Common red grape varieties
    static let commonRedGrapes = [
        "Cabernet Sauvignon",
        "Merlot",
        "Pinot Noir",
        "Syrah",
        "Shiraz",
        "Malbec",
        "Tempranillo",
        "Sangiovese",
        "Nebbiolo",
        "Grenache",
        "Garnacha",
        "Zinfandel",
        "Cabernet Franc",
        "Mourvèdre",
        "Petit Verdot",
        "Gamay",
        "Barbera",
        "Primitivo"
    ]
    
    /// Common white grape varieties
    static let commonWhiteGrapes = [
        "Chardonnay",
        "Sauvignon Blanc",
        "Riesling",
        "Pinot Grigio",
        "Pinot Gris",
        "Gewürztraminer",
        "Viognier",
        "Chenin Blanc",
        "Sémillon",
        "Muscadet",
        "Albariño",
        "Grüner Veltliner",
        "Marsanne",
        "Roussanne",
        "Vermentino",
        "Trebbiano"
    ]
    
    /// All common grape varieties
    static var allCommonGrapes: [(name: String, color: GrapeColor)] {
        commonRedGrapes.map { ($0, .red) } + commonWhiteGrapes.map { ($0, .white) }
    }
}
