//
//  StorageCondition.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Quick-pick storage conditions for wine cellar entries
enum StorageCondition: String, Codable, CaseIterable, Identifiable {
    case wineFridge = "Wine Fridge"
    case cellar = "Cellar"
    case cooler = "Wine Cooler"
    case roomTemperature = "Room Temperature"
    case other = "Other"
    
    var id: String { rawValue }
    
    var displayName: String { rawValue }
    
    var description: String {
        switch self {
        case .wineFridge:
            return "Temperature-controlled wine refrigerator (12-14°C)"
        case .cellar:
            return "Underground or temperature-stable cellar"
        case .cooler:
            return "Small wine cooler or beverage fridge"
        case .roomTemperature:
            return "Standard room conditions (may vary)"
        case .other:
            return "Other storage conditions"
        }
    }
    
    var systemImage: String {
        switch self {
        case .wineFridge: return "refrigerator"
        case .cellar: return "building.columns"
        case .cooler: return "snowflake"
        case .roomTemperature: return "house"
        case .other: return "questionmark.circle"
        }
    }
    
    /// Ideal for long-term aging?
    var suitableForAging: Bool {
        switch self {
        case .wineFridge, .cellar:
            return true
        case .cooler, .roomTemperature, .other:
            return false
        }
    }
}
