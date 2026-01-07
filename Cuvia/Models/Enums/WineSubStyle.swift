//
//  WineSubStyle.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Sub-style categories for wines, providing more granular classification
enum WineSubStyle: String, Codable, CaseIterable, Identifiable {
    // Red sub-styles
    case lightRed
    case mediumRed
    case fullBodiedRed
    case fortifiedRed
    
    // White sub-styles
    case lightCrispWhite
    case aromaticWhite
    case fullBodiedWhite
    case dessertWhite
    
    // Rosé sub-styles
    case paleRose
    case darkRose
    
    // Sparkling sub-styles
    case champagne
    case cremant
    case prosecco
    case cava
    case petNat
    case sparklingOther
    
    // Orange sub-styles
    case skinContact
    
    // Fortified sub-styles
    case sherry
    case port
    case madeira
    case vermouth
    
    // Dessert sub-styles
    case lateHarvest
    case nobleRot
    case iceWine
    case vinSanto
    
    // User-defined
    case custom
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        // Red
        case .lightRed: return "Light Red"
        case .mediumRed: return "Medium Red"
        case .fullBodiedRed: return "Full-Bodied Red"
        case .fortifiedRed: return "Fortified Red"
        // White
        case .lightCrispWhite: return "Light & Crisp"
        case .aromaticWhite: return "Aromatic"
        case .fullBodiedWhite: return "Full-Bodied"
        case .dessertWhite: return "Dessert White"
        // Rosé
        case .paleRose: return "Pale/Provence Style"
        case .darkRose: return "Darker/Tavel Style"
        // Sparkling
        case .champagne: return "Champagne"
        case .cremant: return "Crémant"
        case .prosecco: return "Prosecco"
        case .cava: return "Cava"
        case .petNat: return "Pét-Nat"
        case .sparklingOther: return "Other Sparkling"
        // Orange
        case .skinContact: return "Skin-Contact"
        // Fortified
        case .sherry: return "Sherry"
        case .port: return "Port"
        case .madeira: return "Madeira"
        case .vermouth: return "Vermouth"
        // Dessert
        case .lateHarvest: return "Late Harvest"
        case .nobleRot: return "Noble Rot (Botrytis)"
        case .iceWine: return "Ice Wine"
        case .vinSanto: return "Vin Santo"
        // Custom
        case .custom: return "Custom"
        }
    }
    
    var description: String {
        switch self {
        // Red
        case .lightRed: return "Light-bodied reds like Pinot Noir, Gamay"
        case .mediumRed: return "Medium-bodied reds like Merlot, Sangiovese"
        case .fullBodiedRed: return "Full-bodied reds like Cabernet Sauvignon, Syrah"
        case .fortifiedRed: return "Fortified reds like Port, Banyuls"
        // White
        case .lightCrispWhite: return "Crisp whites like Muscadet, Picpoul"
        case .aromaticWhite: return "Aromatic whites like Riesling, Gewürztraminer"
        case .fullBodiedWhite: return "Rich whites like oaked Chardonnay"
        case .dessertWhite: return "Sweet whites like Sauternes"
        // Rosé
        case .paleRose: return "Light, delicate rosés"
        case .darkRose: return "Fuller, darker rosés"
        // Sparkling
        case .champagne: return "Traditional method from Champagne"
        case .cremant: return "Traditional method from other French regions"
        case .prosecco: return "Charmat method from Veneto"
        case .cava: return "Traditional method from Spain"
        case .petNat: return "Ancestral method natural sparkling"
        case .sparklingOther: return "Other sparkling wines"
        // Orange
        case .skinContact: return "White grapes with skin contact"
        // Fortified
        case .sherry: return "Fortified wines from Jerez"
        case .port: return "Fortified wines from Douro"
        case .madeira: return "Fortified wines from Madeira"
        case .vermouth: return "Aromatized fortified wines"
        // Dessert
        case .lateHarvest: return "Wines from late-picked grapes"
        case .nobleRot: return "Wines affected by Botrytis cinerea"
        case .iceWine: return "Wines from frozen grapes"
        case .vinSanto: return "Italian dried grape wines"
        // Custom
        case .custom: return "User-defined style"
        }
    }
    
    /// The parent wine color for this sub-style
    var parentColor: WineColor {
        switch self {
        case .lightRed, .mediumRed, .fullBodiedRed, .fortifiedRed:
            return .red
        case .lightCrispWhite, .aromaticWhite, .fullBodiedWhite, .dessertWhite:
            return .white
        case .paleRose, .darkRose:
            return .rose
        case .champagne, .cremant, .prosecco, .cava, .petNat, .sparklingOther:
            return .sparkling
        case .skinContact:
            return .orange
        case .sherry, .port, .madeira, .vermouth:
            return .fortified
        case .lateHarvest, .nobleRot, .iceWine, .vinSanto:
            return .dessert
        case .custom:
            return .red // Default, will use customSubStyle
        }
    }
    
    /// Returns the sub-styles available for a given wine color
    static func subStyles(for color: WineColor) -> [WineSubStyle] {
        switch color {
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
