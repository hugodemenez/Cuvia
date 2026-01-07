//
//  CellarEntry.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// A cellar inventory entry for a wine, tracking quantity, storage, and purchase info
@Model
final class CellarEntry {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Inventory
    
    var quantity: Int = 1
    
    // MARK: - Storage
    
    /// Free text location (e.g., "Rack A, Slot 3")
    var storageLocation: String?
    
    /// Quick-pick storage condition (stored as raw value)
    private var storageConditionRawValue: String = StorageCondition.other.rawValue
    
    /// Storage condition
    var storageCondition: StorageCondition {
        get { StorageCondition(rawValue: storageConditionRawValue) ?? .other }
        set { storageConditionRawValue = newValue.rawValue }
    }
    
    /// Additional storage notes (free text for AI understanding)
    var storageNotes: String?
    
    // MARK: - Purchase Information
    
    var purchaseDate: Date?
    
    /// Purchase amount (use with purchaseCurrency)
    var purchaseAmount: Decimal?
    
    /// ISO 4217 currency code (e.g., "EUR", "USD", "GBP")
    var purchaseCurrency: String = "EUR"
    
    /// Where the wine was purchased
    var purchaseLocation: String?
    
    // MARK: - Drinking Window
    
    /// Year from which the wine is ready to drink
    var drinkFrom: Int?
    
    /// Year by which the wine should be consumed
    var drinkUntil: Int?
    
    // MARK: - Relationships
    
    var wine: Wine?
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        quantity: Int = 1,
        storageLocation: String? = nil,
        storageCondition: StorageCondition = .other,
        storageNotes: String? = nil,
        purchaseDate: Date? = nil,
        purchaseAmount: Decimal? = nil,
        purchaseCurrency: String = "EUR",
        purchaseLocation: String? = nil,
        drinkFrom: Int? = nil,
        drinkUntil: Int? = nil
    ) {
        self.id = UUID()
        self.quantity = quantity
        self.storageLocation = storageLocation
        self.storageConditionRawValue = storageCondition.rawValue
        self.storageNotes = storageNotes
        self.purchaseDate = purchaseDate
        self.purchaseAmount = purchaseAmount
        self.purchaseCurrency = purchaseCurrency
        self.purchaseLocation = purchaseLocation
        self.drinkFrom = drinkFrom
        self.drinkUntil = drinkUntil
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Formatted purchase price
    var formattedPrice: String? {
        guard let amount = purchaseAmount else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = purchaseCurrency
        return formatter.string(from: amount as NSDecimalNumber)
    }
    
    /// Total value (price × quantity)
    var totalValue: Decimal? {
        guard let amount = purchaseAmount else { return nil }
        return amount * Decimal(quantity)
    }
    
    /// Formatted total value
    var formattedTotalValue: String? {
        guard let total = totalValue else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = purchaseCurrency
        return formatter.string(from: total as NSDecimalNumber)
    }
    
    /// Whether the wine is currently in its optimal drinking window
    var isInDrinkingWindow: Bool {
        let currentYear = Calendar.current.component(.year, from: Date())
        let afterStart = drinkFrom.map { currentYear >= $0 } ?? true
        let beforeEnd = drinkUntil.map { currentYear <= $0 } ?? true
        return afterStart && beforeEnd
    }
    
    /// Status of the drinking window
    var drinkingWindowStatus: DrinkingWindowStatus {
        let currentYear = Calendar.current.component(.year, from: Date())
        
        if let until = drinkUntil, currentYear > until {
            return .pastPeak
        }
        
        if let from = drinkFrom {
            if currentYear < from {
                return .tooYoung
            }
        }
        
        if let until = drinkUntil {
            let yearsRemaining = until - currentYear
            if yearsRemaining <= 2 {
                return .drinkSoon
            }
        }
        
        return .optimal
    }
    
    /// Display string for the drinking window
    var drinkingWindowDisplay: String? {
        guard drinkFrom != nil || drinkUntil != nil else { return nil }
        
        let from = drinkFrom.map { String($0) } ?? "Now"
        let until = drinkUntil.map { String($0) } ?? "..."
        
        return "\(from) - \(until)"
    }
    
    /// Full storage description for AI understanding
    var fullStorageDescription: String {
        var parts: [String] = []
        
        parts.append(storageCondition.displayName)
        
        if let location = storageLocation, !location.isEmpty {
            parts.append("Location: \(location)")
        }
        
        if let notes = storageNotes, !notes.isEmpty {
            parts.append(notes)
        }
        
        return parts.joined(separator: ". ")
    }
    
    // MARK: - Methods
    
    /// Add bottles to inventory
    func addBottles(_ count: Int) {
        quantity += count
        modifiedAt = Date()
    }
    
    /// Remove bottles from inventory
    func removeBottles(_ count: Int) {
        quantity = max(0, quantity - count)
        modifiedAt = Date()
    }
    
    /// Drink a bottle (removes 1 from inventory)
    func drinkBottle() {
        removeBottles(1)
    }
}

// MARK: - Drinking Window Status

enum DrinkingWindowStatus: String, CaseIterable {
    case tooYoung = "Too Young"
    case optimal = "Optimal"
    case drinkSoon = "Drink Soon"
    case pastPeak = "Past Peak"
    
    var systemImage: String {
        switch self {
        case .tooYoung: return "hourglass"
        case .optimal: return "checkmark.circle.fill"
        case .drinkSoon: return "exclamationmark.triangle.fill"
        case .pastPeak: return "xmark.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .tooYoung: return "blue"
        case .optimal: return "green"
        case .drinkSoon: return "orange"
        case .pastPeak: return "red"
        }
    }
}
