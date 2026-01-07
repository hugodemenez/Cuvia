//
//  SubscriptionStatus.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// User's subscription tier
enum SubscriptionStatus: String, Codable, CaseIterable, Identifiable {
    case free
    case payAsYouGo
    case unlimited
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .free: return "Free"
        case .payAsYouGo: return "Pay As You Go"
        case .unlimited: return "Unlimited"
        }
    }
    
    var description: String {
        switch self {
        case .free:
            return "5 free scans included"
        case .payAsYouGo:
            return "Purchase scan packs as needed"
        case .unlimited:
            return "Unlimited scans with subscription"
        }
    }
    
    /// Whether this tier allows unlimited scans
    var hasUnlimitedScans: Bool {
        self == .unlimited
    }
}
