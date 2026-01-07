//
//  CurrencyFormatter.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Formatter utilities for currency display
struct CurrencyFormatter {
    
    // MARK: - Shared Formatters
    
    private static var formatters: [String: NumberFormatter] = [:]
    
    /// Get a cached number formatter for a currency
    private static func formatter(for currencyCode: String) -> NumberFormatter {
        if let cached = formatters[currencyCode] {
            return cached
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        
        formatters[currencyCode] = formatter
        return formatter
    }
    
    // MARK: - Formatting Methods
    
    /// Format a decimal amount with currency
    /// - Parameters:
    ///   - amount: The amount to format
    ///   - currencyCode: ISO 4217 currency code
    /// - Returns: Formatted string (e.g., "€25.00")
    static func format(_ amount: Decimal, currencyCode: String) -> String {
        let formatter = Self.formatter(for: currencyCode)
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(currencyCode) \(amount)"
    }
    
    /// Format a double amount with currency
    static func format(_ amount: Double, currencyCode: String) -> String {
        format(Decimal(amount), currencyCode: currencyCode)
    }
    
    /// Format with base currency conversion
    /// - Parameters:
    ///   - amount: Original amount
    ///   - originalCurrency: Original currency code
    ///   - baseCurrency: Target base currency code
    ///   - service: Currency service for conversion
    /// - Returns: Formatted string with conversion (e.g., "€25.00 (~$27.00)")
    @MainActor
    static func formatWithConversion(
        _ amount: Decimal,
        originalCurrency: String,
        baseCurrency: String,
        service: CurrencyService
    ) -> String {
        let original = format(amount, currencyCode: originalCurrency)
        
        // If same currency, just return the formatted original
        guard originalCurrency != baseCurrency else {
            return original
        }
        
        // Convert and add the base currency equivalent
        if let converted = service.convert(amount, from: originalCurrency, to: baseCurrency) {
            let convertedFormatted = format(converted, currencyCode: baseCurrency)
            return "\(original) (~\(convertedFormatted))"
        }
        
        return original
    }
    
    /// Format a range of prices
    /// - Parameters:
    ///   - min: Minimum amount
    ///   - max: Maximum amount
    ///   - currencyCode: Currency code
    /// - Returns: Formatted range (e.g., "€20 - €50")
    static func formatRange(min: Decimal, max: Decimal, currencyCode: String) -> String {
        let minFormatted = format(min, currencyCode: currencyCode)
        let maxFormatted = format(max, currencyCode: currencyCode)
        return "\(minFormatted) - \(maxFormatted)"
    }
    
    /// Format total value for cellar summary
    /// - Parameters:
    ///   - amount: Total value
    ///   - currencyCode: Currency code
    ///   - approximate: Whether the value is approximate (mixed currencies)
    /// - Returns: Formatted string
    static func formatTotal(_ amount: Decimal, currencyCode: String, approximate: Bool = false) -> String {
        let formatted = format(amount, currencyCode: currencyCode)
        return approximate ? "~\(formatted)" : formatted
    }
    
    /// Get just the currency symbol
    static func symbol(for currencyCode: String) -> String {
        let formatter = Self.formatter(for: currencyCode)
        return formatter.currencySymbol ?? currencyCode
    }
    
    /// Format as compact number (for large values)
    /// - Parameters:
    ///   - amount: The amount
    ///   - currencyCode: Currency code
    /// - Returns: Compact format (e.g., "$1.2K", "€3.5M")
    static func formatCompact(_ amount: Decimal, currencyCode: String) -> String {
        let doubleAmount = Double(truncating: amount as NSDecimalNumber)
        let symbol = Self.symbol(for: currencyCode)
        
        switch doubleAmount {
        case 1_000_000_000...:
            return String(format: "%@%.1fB", symbol, doubleAmount / 1_000_000_000)
        case 1_000_000...:
            return String(format: "%@%.1fM", symbol, doubleAmount / 1_000_000)
        case 1_000...:
            return String(format: "%@%.1fK", symbol, doubleAmount / 1_000)
        default:
            return format(amount, currencyCode: currencyCode)
        }
    }
}

// MARK: - Decimal Extension

extension Decimal {
    /// Format this decimal as currency
    func formatted(as currencyCode: String) -> String {
        CurrencyFormatter.format(self, currencyCode: currencyCode)
    }
}

// MARK: - CellarEntry Extension

extension CellarEntry {
    /// Format purchase price with optional base currency conversion
    @MainActor
    func formattedPriceWithConversion(baseCurrency: String, service: CurrencyService) -> String? {
        guard let amount = purchaseAmount else { return nil }
        return CurrencyFormatter.formatWithConversion(
            amount,
            originalCurrency: purchaseCurrency,
            baseCurrency: baseCurrency,
            service: service
        )
    }
    
    /// Format total value with optional base currency conversion
    @MainActor
    func formattedTotalValueWithConversion(baseCurrency: String, service: CurrencyService) -> String? {
        guard let total = totalValue else { return nil }
        return CurrencyFormatter.formatWithConversion(
            total,
            originalCurrency: purchaseCurrency,
            baseCurrency: baseCurrency,
            service: service
        )
    }
}
