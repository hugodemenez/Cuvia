//
//  WineSummaryService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import FoundationModels

/// Service for generating AI-powered wine summaries using Apple Foundation Models
@MainActor
@Observable
final class WineSummaryService {
    var isGenerating = false
    var error: Error?
    
    private var session: LanguageModelSession?
    
    /// Check if Foundation Models are available on this device
    static var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }
    
    /// Generate a wine summary with terroir background and food pairings
    func generateSummary(for wine: Wine) async -> WineSummary? {
        guard Self.isAvailable else { return nil }
        
        isGenerating = true
        error = nil
        defer { isGenerating = false }
        
        do {
            let model = SystemLanguageModel.default
            session = LanguageModelSession(model: model)
            
            let prompt = buildPrompt(for: wine)
            let response = try await session?.respond(to: prompt)
            
            return parseResponse(response?.content ?? "")
        } catch {
            self.error = error
            return nil
        }
    }
    
    private func buildPrompt(for wine: Wine) -> String {
        var details: [String] = []
        
        details.append("Wine: \(wine.name)")
        if let vintage = wine.vintage { details.append("Vintage: \(vintage)") }
        details.append("Type: \(wine.color.displayName)")
        if let subStyle = wine.subStyleDisplayName { details.append("Style: \(subStyle)") }
        if let region = wine.region { details.append("Region: \(region.fullName)") }
        if let producer = wine.producer { details.append("Producer: \(producer.name)") }
        if !wine.grapes.isEmpty { details.append("Grapes: \(wine.grapesDisplayString)") }
        
        return """
        You are a sommelier. Given this wine, provide:
        1. A brief description of the region/terroir (2-3 sentences)
        2. 3-5 food pairing suggestions
        
        Wine details:
        \(details.joined(separator: "\n"))
        
        Format your response as:
        TERROIR:
        [Your terroir description]
        
        PAIRINGS:
        - [Pairing 1]
        - [Pairing 2]
        - [Pairing 3]
        """
    }
    
    /// Parse a response string into a WineSummary - exposed for testing
    func parseResponse(_ response: String) -> WineSummary {
        var terroir = ""
        var pairings: [String] = []
        
        if let terroirRange = response.range(of: "TERROIR:") {
            let afterTerroir = response[terroirRange.upperBound...]
            if let pairingsStart = afterTerroir.range(of: "PAIRINGS:") {
                terroir = String(afterTerroir[..<pairingsStart.lowerBound])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                terroir = String(afterTerroir).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        if let pairingsRange = response.range(of: "PAIRINGS:") {
            let afterPairings = String(response[pairingsRange.upperBound...])
            pairings = afterPairings
                .components(separatedBy: "\n")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { $0.hasPrefix("-") || $0.hasPrefix("•") }
                .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "-•").union(.whitespaces)) }
                .filter { !$0.isEmpty }
        }
        
        return WineSummary(terroir: terroir, pairings: pairings)
    }
}

/// Structured wine summary with terroir and food pairings
struct WineSummary {
    let terroir: String
    let pairings: [String]
    
    var isEmpty: Bool { terroir.isEmpty && pairings.isEmpty }
}
