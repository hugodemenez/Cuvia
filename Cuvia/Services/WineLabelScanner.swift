//
//  WineLabelScanner.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import Vision
import UIKit

@MainActor
@Observable
final class WineLabelScanner {
    var recognizedText: [String] = []
    var isProcessing = false
    var error: Error?
    
    private let supportedLanguages = ["en-US", "fr-FR", "it-IT", "es-ES", "de-DE", "pt-PT"]
    
    func scanImage(_ image: UIImage) async {
        guard let cgImage = image.cgImage else {
            error = ScannerError.invalidImage
            return
        }
        
        isProcessing = true
        error = nil
        recognizedText = []
        
        do {
            let results = try await performTextRecognition(on: cgImage)
            recognizedText = results
        } catch {
            self.error = error
        }
        
        isProcessing = false
    }
    
    private func performTextRecognition(on image: CGImage) async throws -> [String] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: [])
                    return
                }
                
                let recognizedStrings = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }
                
                continuation.resume(returning: recognizedStrings)
            }
            
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = supportedLanguages
            
            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    func parseWineInfo() -> ParsedWineInfo {
        var info = ParsedWineInfo()
        
        let allText = recognizedText.joined(separator: " ")
        
        // Extract vintage year (4 digits between 1900-2099)
        let vintagePattern = #"\b(19|20)\d{2}\b"#
        if let vintageMatch = allText.range(of: vintagePattern, options: .regularExpression) {
            info.vintage = Int(allText[vintageMatch])
        }
        
        // Extract alcohol content
        let alcoholPattern = #"\b\d{1,2}[.,]\d{1,2}\s*%"#
        if let alcoholMatch = allText.range(of: alcoholPattern, options: .regularExpression) {
            let alcoholString = String(allText[alcoholMatch])
                .replacingOccurrences(of: ",", with: ".")
                .replacingOccurrences(of: "%", with: "")
                .trimmingCharacters(in: .whitespaces)
            info.alcoholContent = Double(alcoholString)
        }
        
        // Extract bottle size
        let sizePattern = #"\b(\d{3,4})\s*ml\b"#
        if let sizeMatch = allText.range(of: sizePattern, options: [.regularExpression, .caseInsensitive]) {
            let sizeString = String(allText[sizeMatch])
                .lowercased()
                .replacingOccurrences(of: "ml", with: "")
                .trimmingCharacters(in: .whitespaces)
            info.bottleSize = Int(sizeString)
        }
        
        // Region to country mapping
        let regionCountryMap: [String: String] = [
            // France
            "Bordeaux": "France", "Burgundy": "France", "Bourgogne": "France",
            "Champagne": "France", "Loire": "France", "Rhône": "France", "Rhone": "France",
            "Alsace": "France", "Provence": "France", "Languedoc": "France",
            "Côtes du Rhône": "France", "Médoc": "France", "Saint-Émilion": "France",
            "Pauillac": "France", "Margaux": "France", "Pomerol": "France",
            "Sancerre": "France", "Chablis": "France", "Beaujolais": "France",
            // Italy
            "Tuscany": "Italy", "Toscana": "Italy", "Piedmont": "Italy", "Piemonte": "Italy",
            "Veneto": "Italy", "Chianti": "Italy", "Barolo": "Italy", "Barbaresco": "Italy",
            "Brunello": "Italy", "Montalcino": "Italy", "Prosecco": "Italy",
            // Spain
            "Rioja": "Spain", "Ribera del Duero": "Spain", "Priorat": "Spain",
            "Penedès": "Spain", "Jerez": "Spain", "Rueda": "Spain",
            // USA
            "Napa Valley": "USA", "Sonoma": "USA", "Willamette": "USA",
            "Paso Robles": "USA", "Santa Barbara": "USA",
            // Australia
            "Barossa": "Australia", "McLaren Vale": "Australia", "Hunter Valley": "Australia",
            // New Zealand
            "Marlborough": "New Zealand", "Hawke's Bay": "New Zealand",
            // Germany
            "Mosel": "Germany", "Rheingau": "Germany", "Pfalz": "Germany",
            // Portugal
            "Douro": "Portugal", "Alentejo": "Portugal", "Dão": "Portugal",
            // Argentina
            "Mendoza": "Argentina",
            // Chile
            "Maipo": "Chile", "Colchagua": "Chile",
            // South Africa
            "Stellenbosch": "South Africa", "Franschhoek": "South Africa",
        ]
        
        for (region, country) in regionCountryMap {
            if allText.localizedCaseInsensitiveContains(region) {
                info.region = region
                info.country = country
                break
            }
        }
        
        // If no region found, check for country mentions
        if info.country == nil {
            let countries = ["France", "Italy", "Spain", "USA", "Australia", "New Zealand", 
                           "Germany", "Portugal", "Argentina", "Chile", "South Africa",
                           "Austria", "Greece", "Hungary"]
            for country in countries {
                if allText.localizedCaseInsensitiveContains(country) {
                    info.country = country
                    break
                }
            }
        }
        
        // Look for appellation keywords
        let appellationKeywords = ["AOC", "AOP", "DOC", "DOCG", "DO", "AVA", "Grand Cru", 
                                   "Premier Cru", "1er Cru", "Riserva", "Reserva", "Gran Reserva"]
        for keyword in appellationKeywords {
            if allText.localizedCaseInsensitiveContains(keyword) {
                // Try to extract the full appellation phrase
                info.appellation = keyword
                break
            }
        }
        
        // Common grape varieties
        let grapeVarieties = [
            "Cabernet Sauvignon", "Merlot", "Pinot Noir", "Syrah", "Shiraz",
            "Chardonnay", "Sauvignon Blanc", "Riesling", "Pinot Grigio", "Pinot Gris",
            "Malbec", "Tempranillo", "Sangiovese", "Nebbiolo", "Grenache", "Garnacha",
            "Zinfandel", "Gewürztraminer", "Viognier", "Chenin Blanc", "Sémillon"
        ]
        
        info.grapeVarieties = grapeVarieties.filter { grape in
            allText.localizedCaseInsensitiveContains(grape)
        }
        
        // First substantial text line is often the wine name
        if let firstName = recognizedText.first(where: { $0.count > 3 && !$0.contains("%") }) {
            info.possibleName = firstName
        }
        
        // Try to identify producer (often contains keywords)
        let producerKeywords = ["château", "chateau", "domaine", "maison", "cave", "bodega", 
                                "cantina", "weingut", "estate", "vineyards", "winery", "cellars"]
        for line in recognizedText {
            let lowerLine = line.lowercased()
            for keyword in producerKeywords {
                if lowerLine.contains(keyword) {
                    info.producer = line
                    break
                }
            }
            if info.producer != nil { break }
        }
        
        return info
    }
}

/// Parsed wine information from label scanning
struct ParsedWineInfo {
    var possibleName: String?
    var vintage: Int?
    var alcoholContent: Double?
    var bottleSize: Int?
    var region: String?
    var country: String?
    var grapeVarieties: [String] = []
    var producer: String?
    var appellation: String?
    
    // User-overridable color and style
    var overrideColor: WineColor?
    var overrideSubStyle: WineSubStyle?
    
    // MARK: - Style Detection
    
    /// Suggested wine color based on parsed information (or user override)
    var suggestedColor: WineColor {
        if let override = overrideColor {
            return override
        }
        let (color, _) = WineStyleDetector.detectStyle(
            grapes: grapeVarieties,
            region: region,
            wineNameHint: possibleName
        )
        return color
    }
    
    /// Suggested sub-style based on parsed information (or user override)
    var suggestedSubStyle: WineSubStyle? {
        if let override = overrideSubStyle {
            return override
        }
        let (_, subStyle) = WineStyleDetector.detectStyle(
            grapes: grapeVarieties,
            region: region,
            wineNameHint: possibleName
        )
        return subStyle
    }
    
    // MARK: - Conversion to Wine Model
    
    /// Create a new Wine object from parsed info (requires ModelContext for relationships)
    /// Note: This creates a basic wine without relationships. Use WineRepository for full creation.
    func toWine(scanSource: ScanSource = .camera) -> Wine {
        let wine = Wine(
            name: possibleName ?? "Unknown Wine",
            vintage: vintage,
            alcoholContent: alcoholContent,
            color: suggestedColor,
            subStyle: suggestedSubStyle,
            scanSource: scanSource
        )
        return wine
    }
    
    /// Check if we have enough information to create a wine
    var hasMinimalInfo: Bool {
        possibleName != nil || vintage != nil || !grapeVarieties.isEmpty
    }
    
    /// Summary of parsed information for display
    var summary: String {
        var parts: [String] = []
        
        if let name = possibleName {
            parts.append("Name: \(name)")
        }
        if let vintage = vintage {
            parts.append("Vintage: \(vintage)")
        }
        if let region = region {
            parts.append("Region: \(region)")
        }
        if !grapeVarieties.isEmpty {
            parts.append("Grapes: \(grapeVarieties.joined(separator: ", "))")
        }
        if let alcohol = alcoholContent {
            parts.append("Alcohol: \(String(format: "%.1f", alcohol))%")
        }
        
        return parts.isEmpty ? "No information detected" : parts.joined(separator: "\n")
    }
}

enum ScannerError: LocalizedError {
    case invalidImage
    case recognitionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Unable to process the image"
        case .recognitionFailed:
            return "Text recognition failed"
        }
    }
}
