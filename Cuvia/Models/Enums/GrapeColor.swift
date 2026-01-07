//
//  GrapeColor.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI

/// Color classification for grape varieties
enum GrapeColor: String, Codable, CaseIterable, Identifiable {
    case red
    case white
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .red: return "Red"
        case .white: return "White"
        }
    }
    
    var color: Color {
        switch self {
        case .red: return .red
        case .white: return .yellow
        }
    }
}
