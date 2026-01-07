//
//  TemperatureUnit.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Temperature unit preference
enum TemperatureUnit: String, Codable, CaseIterable, Identifiable {
    case celsius
    case fahrenheit
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .celsius: return "Celsius (°C)"
        case .fahrenheit: return "Fahrenheit (°F)"
        }
    }
    
    var symbol: String {
        switch self {
        case .celsius: return "°C"
        case .fahrenheit: return "°F"
        }
    }
    
    /// Convert a temperature value to this unit from Celsius
    func fromCelsius(_ celsius: Double) -> Double {
        switch self {
        case .celsius:
            return celsius
        case .fahrenheit:
            return (celsius * 9/5) + 32
        }
    }
    
    /// Convert a temperature value from this unit to Celsius
    func toCelsius(_ value: Double) -> Double {
        switch self {
        case .celsius:
            return value
        case .fahrenheit:
            return (value - 32) * 5/9
        }
    }
}
