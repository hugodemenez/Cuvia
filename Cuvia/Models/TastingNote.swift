//
//  TastingNote.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// A tasting note for a wine
@Model
final class TastingNote {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Basic Information
    
    var date: Date = Date()
    var rating: Int?  // 1-100 scale
    
    // MARK: - Tasting Components
    
    var appearance: String?
    var nose: String?
    var palate: String?
    var finish: String?
    var overallNotes: String?
    
    // MARK: - Context
    
    var pairings: [String] = []
    var occasion: String?
    
    // MARK: - Relationships
    
    var wine: Wine?
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        date: Date = Date(),
        rating: Int? = nil,
        appearance: String? = nil,
        nose: String? = nil,
        palate: String? = nil,
        finish: String? = nil,
        overallNotes: String? = nil,
        pairings: [String] = [],
        occasion: String? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.rating = rating
        self.appearance = appearance
        self.nose = nose
        self.palate = palate
        self.finish = finish
        self.overallNotes = overallNotes
        self.pairings = pairings
        self.occasion = occasion
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Formatted rating string
    var formattedRating: String? {
        guard let rating = rating else { return nil }
        if rating <= 5 {
            // Display as stars for 1-5 scale
            return String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating)
        }
        // Display as points for 100-point scale
        return "\(rating)/100"
    }
    
    /// Rating as a 5-star equivalent
    var starsEquivalent: Int? {
        guard let rating = rating else { return nil }
        if rating <= 5 {
            return rating
        }
        // Convert 100-point to 5-star (assume 50-100 range maps to 1-5)
        let normalized = max(0, min(rating - 50, 50))
        return max(1, (normalized / 10) + 1)
    }
    
    /// Whether the note has any tasting details
    var hasDetails: Bool {
        appearance != nil || nose != nil || palate != nil || finish != nil
    }
    
    /// Pairings as a comma-separated string
    var pairingsDisplayString: String {
        pairings.joined(separator: ", ")
    }
}
