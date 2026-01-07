//
//  UserPreferences.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

/// User preferences and settings, including subscription status
@Model
final class UserPreferences {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Display Preferences
    
    /// Base currency for displaying values (ISO 4217)
    var baseCurrency: String = "EUR"
    
    /// Temperature unit preference
    private var temperatureUnitRawValue: String = TemperatureUnit.celsius.rawValue
    
    var temperatureUnit: TemperatureUnit {
        get { TemperatureUnit(rawValue: temperatureUnitRawValue) ?? .celsius }
        set { temperatureUnitRawValue = newValue.rawValue }
    }
    
    /// Rating style preference (5-star vs 100-point)
    var prefersFiveStarRating: Bool = true
    
    // MARK: - Notification Preferences
    
    var showDrinkingWindowAlerts: Bool = true
    
    // MARK: - Onboarding
    
    var hasCompletedOnboarding: Bool = false
    
    // MARK: - Subscription & Usage
    
    /// Number of free scans remaining
    var freeScansRemaining: Int = 5
    
    /// Number of purchased scan credits remaining
    var purchasedScansRemaining: Int = 0
    
    /// Current subscription status
    private var subscriptionStatusRawValue: String = SubscriptionStatus.free.rawValue
    
    var subscriptionStatus: SubscriptionStatus {
        get { SubscriptionStatus(rawValue: subscriptionStatusRawValue) ?? .free }
        set { subscriptionStatusRawValue = newValue.rawValue }
    }
    
    /// Date when subscription expires (nil if not subscribed or lifetime)
    var subscriptionExpiresAt: Date?
    
    /// Total scans ever performed
    var totalScansPerformed: Int = 0
    
    // MARK: - Sign in with Apple
    
    /// Apple user identifier (if signed in)
    var appleUserId: String?
    
    /// Whether user has signed in with Apple
    var isSignedIn: Bool {
        appleUserId != nil
    }
    
    // MARK: - Metadata
    
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        baseCurrency: String = "EUR",
        temperatureUnit: TemperatureUnit = .celsius
    ) {
        self.id = UUID()
        self.baseCurrency = baseCurrency
        self.temperatureUnitRawValue = temperatureUnit.rawValue
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// Whether the user can perform a scan
    var canScan: Bool {
        switch subscriptionStatus {
        case .unlimited:
            return true
        case .free:
            return freeScansRemaining > 0
        case .payAsYouGo:
            return purchasedScansRemaining > 0 || freeScansRemaining > 0
        }
    }
    
    /// Total available scans (free + purchased)
    var totalAvailableScans: Int? {
        switch subscriptionStatus {
        case .unlimited:
            return nil // Unlimited
        case .free, .payAsYouGo:
            return freeScansRemaining + purchasedScansRemaining
        }
    }
    
    /// Whether subscription is active
    var hasActiveSubscription: Bool {
        guard subscriptionStatus == .unlimited else { return false }
        if let expiresAt = subscriptionExpiresAt {
            return expiresAt > Date()
        }
        return true // No expiry = lifetime or ongoing
    }
    
    // MARK: - Methods
    
    /// Use a scan credit
    /// Returns true if scan was allowed, false if no credits available
    @discardableResult
    func useScan() -> Bool {
        guard canScan else { return false }
        
        totalScansPerformed += 1
        modifiedAt = Date()
        
        switch subscriptionStatus {
        case .unlimited:
            return true
        case .free:
            freeScansRemaining -= 1
            return true
        case .payAsYouGo:
            if freeScansRemaining > 0 {
                freeScansRemaining -= 1
            } else {
                purchasedScansRemaining -= 1
            }
            return true
        }
    }
    
    /// Add purchased scan credits
    func addPurchasedScans(_ count: Int) {
        purchasedScansRemaining += count
        modifiedAt = Date()
    }
    
    /// Activate unlimited subscription
    func activateUnlimitedSubscription(expiresAt: Date? = nil) {
        subscriptionStatus = .unlimited
        subscriptionExpiresAt = expiresAt
        modifiedAt = Date()
    }
    
    /// Cancel subscription (reverts to pay-as-you-go if has credits, else free)
    func cancelSubscription() {
        if purchasedScansRemaining > 0 {
            subscriptionStatus = .payAsYouGo
        } else {
            subscriptionStatus = .free
        }
        subscriptionExpiresAt = nil
        modifiedAt = Date()
    }
}
