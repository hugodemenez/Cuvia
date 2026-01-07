//
//  WineColor.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI

/// Primary wine color categories
enum WineColor: String, Codable, CaseIterable, Identifiable {
    case red
    case white
    case rose
    case sparkling
    case orange
    case fortified
    case dessert
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .red: return "Red"
        case .white: return "White"
        case .rose: return "Rosé"
        case .sparkling: return "Sparkling"
        case .orange: return "Orange"
        case .fortified: return "Fortified"
        case .dessert: return "Dessert"
        }
    }
    
    var systemImage: String {
        switch self {
        case .red: return "drop.fill"
        case .white: return "drop"
        case .rose: return "drop.halffull"
        case .sparkling: return "bubbles.and.sparkles"
        case .orange: return "sun.max"
        case .fortified: return "flame"
        case .dessert: return "birthday.cake"
        }
    }
    
    var color: Color {
        switch self {
        case .red: return .red
        case .white: return .yellow
        case .rose: return .pink
        case .sparkling: return .mint
        case .orange: return .orange
        case .fortified: return .brown
        case .dessert: return .purple
        }
    }
    
    /// Sub-styles available for this wine color
    var availableSubStyles: [WineSubStyle] {
        switch self {
        case .red:
            return [.lightRed, .mediumRed, .fullBodiedRed, .fortifiedRed]
        case .white:
            return [.lightCrispWhite, .aromaticWhite, .fullBodiedWhite, .dessertWhite]
        case .rose:
            return [.paleRose, .darkRose]
        case .sparkling:
            return [.champagne, .cremant, .prosecco, .cava, .petNat, .sparklingOther]
        case .orange:
            return [.skinContact]
        case .fortified:
            return [.sherry, .port, .madeira, .vermouth]
        case .dessert:
            return [.lateHarvest, .nobleRot, .iceWine, .vinSanto]
        }
    }
}
