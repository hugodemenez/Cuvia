//
//  ScanSource.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// How a wine was added to the cellar
enum ScanSource: String, Codable, CaseIterable, Identifiable {
    case manual
    case camera
    case photoLibrary
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .manual: return "Manual Entry"
        case .camera: return "Camera Scan"
        case .photoLibrary: return "Photo Library"
        }
    }
    
    var systemImage: String {
        switch self {
        case .manual: return "square.and.pencil"
        case .camera: return "camera"
        case .photoLibrary: return "photo.on.rectangle"
        }
    }
}
