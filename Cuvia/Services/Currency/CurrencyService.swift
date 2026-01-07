//
//  CurrencyService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Service for handling currency conversion with base currency support
@MainActor
@Observable
final class CurrencyService {
    
    // MARK: - Observable Properties
    
    private(set) var exchangeRates: [String: Double] = [:]
    private(set) var lastUpdated: Date?
    private(set) var isLoading: Bool = false
    private(set) var error: CurrencyError?
    
    // MARK: - Private Properties
    
    private var baseCurrency: String = "EUR"
    private let cache = ExchangeRateCache()
    
    // MARK: - Supported Currencies
    
    /// Common currencies for wine purchases
    static let supportedCurrencies: [CurrencyInfo] = [
        CurrencyInfo(code: "EUR", name: "Euro", symbol: "\u{20AC}", flag: "\u{1F1EA}\u{1F1FA}"),
        CurrencyInfo(code: "USD", name: "US Dollar", symbol: "$", flag: "\u{1F1FA}\u{1F1F8}"),
        CurrencyInfo(code: "GBP", name: "British Pound", symbol: "\u{00A3}", flag: "\u{1F1EC}\u{1F1E7}"),
        CurrencyInfo(code: "CHF", name: "Swiss Franc", symbol: "CHF", flag: "\u{1F1E8}\u{1F1ED}"),
        CurrencyInfo(code: "JPY", name: "Japanese Yen", symbol: "\u{00A5}", flag: "\u{1F1EF}\u{1F1F5}"),
        CurrencyInfo(code: "AUD", name: "Australian Dollar", symbol: "A$", flag: "\u{1F1E6}\u{1F1FA}"),
        CurrencyInfo(code: "CAD", name: "Canadian Dollar", symbol: "C$", flag: "\u{1F1E8}\u{1F1E6}"),
        CurrencyInfo(code: "NZD", name: "New Zealand Dollar", symbol: "NZ$", flag: "\u{1F1F3}\u{1F1FF}"),
        CurrencyInfo(code: "ZAR", name: "South African Rand", symbol: "R", flag: "\u{1F1FF}\u{1F1E6}"),
        CurrencyInfo(code: "CNY", name: "Chinese Yuan", symbol: "\u{00A5}", flag: "\u{1F1E8}\u{1F1F3}"),
        CurrencyInfo(code: "HKD", name: "Hong Kong Dollar", symbol: "HK$", flag: "\u{1F1ED}\u{1F1F0}"),
        CurrencyInfo(code: "SGD", name: "Singapore Dollar", symbol: "S$", flag: "\u{1F1F8}\u{1F1EC}"),
        CurrencyInfo(code: "SEK", name: "Swedish Krona", symbol: "kr", flag: "\u{1F1F8}\u{1F1EA}"),
        CurrencyInfo(code: "NOK", name: "Norwegian Krone", symbol: "kr", flag: "\u{1F1F3}\u{1F1F4}"),
        CurrencyInfo(code: "DKK", name: "Danish Krone", symbol: "kr", flag: "\u{1F1E9}\u{1F1F0}"),
        CurrencyInfo(code: "BRL", name: "Brazilian Real", symbol: "R$", flag: "\u{1F1E7}\u{1F1F7}"),
        CurrencyInfo(code: "ARS", name: "Argentine Peso", symbol: "$", flag: "\u{1F1E6}\u{1F1F7}"),
        CurrencyInfo(code: "CLP", name: "Chilean Peso", symbol: "$", flag: "\u{1F1E8}\u{1F1F1}"),
    ]
    
    // MARK: - Fallback Exchange Rates
    
    /// Fallback rates when offline (approximate rates as of 2026)
    private static let fallbackRates: [String: Double] = [
        "EUR": 1.0,
        "USD": 1.08,
        "GBP": 0.86,
        "CHF": 0.94,
        "JPY": 162.0,
        "AUD": 1.65,
        "CAD": 1.47,
        "NZD": 1.78,
        "ZAR": 20.5,
        "CNY": 7.85,
        "HKD": 8.45,
        "SGD": 1.45,
        "SEK": 11.2,
        "NOK": 11.5,
        "DKK": 7.45,
        "BRL": 5.35,
        "ARS": 950.0,
        "CLP": 980.0,
    ]
    
    // MARK: - Initialization
    
    init(baseCurrency: String = "EUR") {
        self.baseCurrency = baseCurrency
        self.exchangeRates = Self.fallbackRates
    }
    
    // MARK: - Public Methods
    
    /// Set the base currency for conversions
    func setBaseCurrency(_ currency: String) {
        baseCurrency = currency
    }
    
    /// Get current base currency
    var currentBaseCurrency: String {
        baseCurrency
    }
    
    /// Convert an amount from one currency to another
    /// - Parameters:
    ///   - amount: The amount to convert
    ///   - from: Source currency code (ISO 4217)
    ///   - to: Target currency code (ISO 4217), defaults to base currency
    /// - Returns: Converted amount, or nil if conversion not possible
    func convert(_ amount: Decimal, from: String, to: String? = nil) -> Decimal? {
        let targetCurrency = to ?? baseCurrency
        
        // Same currency, no conversion needed
        guard from != targetCurrency else { return amount }
        
        // Get rates (relative to EUR as base in our rate table)
        guard let fromRate = exchangeRates[from],
              let toRate = exchangeRates[targetCurrency] else {
            return nil
        }
        
        // Convert: amount in EUR = amount / fromRate
        // Then: result = amount_in_EUR * toRate
        let amountInEUR = Double(truncating: amount as NSDecimalNumber) / fromRate
        let result = amountInEUR * toRate
        
        return Decimal(result)
    }
    
    /// Convert to base currency
    func convertToBase(_ amount: Decimal, from: String) -> Decimal? {
        return convert(amount, from: from, to: baseCurrency)
    }
    
    /// Get exchange rate between two currencies
    func getRate(from: String, to: String) -> Double? {
        guard let fromRate = exchangeRates[from],
              let toRate = exchangeRates[to] else {
            return nil
        }
        return toRate / fromRate
    }
    
    /// Refresh exchange rates from API (placeholder for future implementation)
    func refreshRates() async {
        isLoading = true
        error = nil
        
        // Check cache first
        if let cached = cache.getCachedRates(), !cached.isExpired {
            exchangeRates = cached.rates
            lastUpdated = cached.timestamp
            isLoading = false
            return
        }
        
        // TODO: Implement API call to exchange rate service
        // For now, use fallback rates
        // In production, this would call a service like:
        // - Open Exchange Rates
        // - Fixer.io
        // - ECB rates (free, EUR-based)
        
        // Simulate network delay for testing
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        exchangeRates = Self.fallbackRates
        lastUpdated = Date()
        cache.cacheRates(exchangeRates)
        isLoading = false
    }
    
    /// Get currency info by code
    static func currencyInfo(for code: String) -> CurrencyInfo? {
        supportedCurrencies.first { $0.code == code }
    }
    
    /// Check if a currency is supported
    static func isSupported(_ code: String) -> Bool {
        supportedCurrencies.contains { $0.code == code }
    }
}

// MARK: - Currency Info

struct CurrencyInfo: Identifiable, Hashable {
    let code: String
    let name: String
    let symbol: String
    let flag: String
    
    var id: String { code }
    
    var displayName: String {
        "\(flag) \(code) - \(name)"
    }
    
    var shortDisplayName: String {
        "\(flag) \(code)"
    }
}

// MARK: - Currency Error

enum CurrencyError: Error, LocalizedError {
    case networkError(Error)
    case invalidResponse
    case unsupportedCurrency(String)
    case conversionFailed
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from exchange rate service"
        case .unsupportedCurrency(let code):
            return "Currency '\(code)' is not supported"
        case .conversionFailed:
            return "Currency conversion failed"
        }
    }
}

// MARK: - Exchange Rate Cache

private final class ExchangeRateCache {
    private var cachedRates: CachedRates?
    private let cacheValidityDuration: TimeInterval = 24 * 60 * 60 // 24 hours
    
    struct CachedRates {
        let rates: [String: Double]
        let timestamp: Date
        
        var isExpired: Bool {
            Date().timeIntervalSince(timestamp) > 24 * 60 * 60
        }
    }
    
    func getCachedRates() -> CachedRates? {
        cachedRates
    }
    
    func cacheRates(_ rates: [String: Double]) {
        cachedRates = CachedRates(rates: rates, timestamp: Date())
    }
    
    func clearCache() {
        cachedRates = nil
    }
}
