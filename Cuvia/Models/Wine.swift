//
//  Wine.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// Core wine model representing a wine in the user's collection
@Model
final class Wine {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Basic Information
    
    var name: String = ""
    var vintage: Int?
    var alcoholContent: Double?
    
    // MARK: - Style Classification (Hierarchical)
    
    /// Stored as raw value for SwiftData compatibility
    /// Note: Use `color` computed property for access. This is internal for predicate queries.
    var colorRawValue: String = WineColor.red.rawValue
    
    /// Stored as raw value for SwiftData compatibility
    private var subStyleRawValue: String?
    
    /// For user-extensible sub-styles
    var customSubStyle: String?
    
    /// Primary wine color
    var color: WineColor {
        get { WineColor(rawValue: colorRawValue) ?? .red }
        set { colorRawValue = newValue.rawValue }
    }
    
    /// Sub-style within the color category
    var subStyle: WineSubStyle? {
        get { 
            guard let raw = subStyleRawValue else { return nil }
            return WineSubStyle(rawValue: raw)
        }
        set { subStyleRawValue = newValue?.rawValue }
    }
    
    // MARK: - Scan Source
    
    private var scanSourceRawValue: String = ScanSource.manual.rawValue
    
    var scanSource: ScanSource {
        get { ScanSource(rawValue: scanSourceRawValue) ?? .manual }
        set { scanSourceRawValue = newValue.rawValue }
    }
    
    // MARK: - Relationships
    
    @Relationship(deleteRule: .nullify, inverse: \Producer.wines)
    var producer: Producer?
    
    @Relationship(deleteRule: .nullify, inverse: \Region.wines)
    var region: Region?
    
    @Relationship(deleteRule: .nullify, inverse: \Grape.wines)
    var grapes: [Grape] = []
    
    @Relationship(deleteRule: .cascade, inverse: \TastingNote.wine)
    var tastingNotes: [TastingNote] = []
    
    @Relationship(deleteRule: .cascade, inverse: \CellarEntry.wine)
    var cellarEntry: CellarEntry?
    
    @Relationship(deleteRule: .cascade, inverse: \LabelImage.wine)
    var labelImages: [LabelImage] = []
    
    // MARK: - Metadata
    
    var dateAdded: Date = Date()
    var dateModified: Date = Date()
    var isFavorite: Bool = false
    
    // MARK: - Initialization
    
    init(
        name: String,
        vintage: Int? = nil,
        alcoholContent: Double? = nil,
        color: WineColor = .red,
        subStyle: WineSubStyle? = nil,
        customSubStyle: String? = nil,
        scanSource: ScanSource = .manual,
        producer: Producer? = nil,
        region: Region? = nil,
        grapes: [Grape] = [],
        isFavorite: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.vintage = vintage
        self.alcoholContent = alcoholContent
        self.colorRawValue = color.rawValue
        self.subStyleRawValue = subStyle?.rawValue
        self.customSubStyle = customSubStyle
        self.scanSourceRawValue = scanSource.rawValue
        self.producer = producer
        self.region = region
        self.grapes = grapes
        self.isFavorite = isFavorite
        self.dateAdded = Date()
        self.dateModified = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Display name for the sub-style (uses custom if available)
    var subStyleDisplayName: String? {
        if let custom = customSubStyle, !custom.isEmpty {
            return custom
        }
        return subStyle?.displayName
    }
    
    /// Full display name including vintage
    var displayName: String {
        if let vintage = vintage {
            return "\(name) \(vintage)"
        }
        return name
    }
    
    /// Grape varieties as a comma-separated string
    var grapesDisplayString: String {
        grapes.map { $0.name }.joined(separator: ", ")
    }
    
    /// Whether this wine has any label images
    var hasLabelImages: Bool {
        !labelImages.isEmpty
    }
    
    /// Front label image if available
    var frontLabelImage: LabelImage? {
        labelImages.first { $0.labelType == .front }
    }
    
    /// Back label image if available
    var backLabelImage: LabelImage? {
        labelImages.first { $0.labelType == .back }
    }
    
    /// Current quantity in cellar
    var quantity: Int {
        cellarEntry?.quantity ?? 0
    }
    
    /// Whether there are bottles in the cellar
    var inCellar: Bool {
        quantity > 0
    }
    
    /// Average rating from tasting notes
    var averageRating: Double? {
        let ratings = tastingNotes.compactMap { $0.rating }
        guard !ratings.isEmpty else { return nil }
        return Double(ratings.reduce(0, +)) / Double(ratings.count)
    }
    
    // MARK: - Methods
    
    /// Mark the wine as modified
    func markModified() {
        dateModified = Date()
    }
}
