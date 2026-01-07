//
//  LabelType.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Type of wine label captured
enum LabelType: String, Codable, CaseIterable, Identifiable {
    case front
    case back
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .front: return "Front Label"
        case .back: return "Back Label"
        }
    }
}
