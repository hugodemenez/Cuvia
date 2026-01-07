//
//  WineStyleDetector.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation

/// Service for automatically detecting wine sub-styles based on grapes, region, and other attributes
struct WineStyleDetector {
    
    // MARK: - Main Detection Method
    
    /// Suggest a wine color and sub-style based on available information
    /// - Parameters:
    ///   - grapes: List of grape names
    ///   - region: Region name (optional)
    ///   - wineNameHint: Wine name that might contain style hints (optional)
    /// - Returns: Tuple of suggested color and sub-style
    static func detectStyle(
        grapes: [String],
        region: String? = nil,
        wineNameHint: String? = nil
    ) -> (color: WineColor, subStyle: WineSubStyle?) {
        
        // Check for special wine types first (from name hints)
        if let nameHint = wineNameHint?.lowercased() {
            if let specialStyle = detectSpecialStyle(from: nameHint) {
                return specialStyle
            }
        }
        
        // Check region-based detection for sparkling, fortified, etc.
        if let region = region {
            if let regionStyle = detectFromRegion(region) {
                return regionStyle
            }
        }
        
        // Determine base color from grapes
        let grapeColor = determineGrapeColor(from: grapes)
        
        // Determine sub-style based on grapes and region
        let subStyle = determineSubStyle(
            baseColor: grapeColor,
            grapes: grapes,
            region: region
        )
        
        return (grapeColor, subStyle)
    }
    
    // MARK: - Special Style Detection
    
    private static func detectSpecialStyle(from name: String) -> (WineColor, WineSubStyle?)? {
        // Sparkling indicators
        let sparklingKeywords = ["champagne", "crémant", "cremant", "prosecco", "cava", "spumante", 
                                  "sparkling", "brut", "mousseux", "sekt", "pét-nat", "pet nat"]
        for keyword in sparklingKeywords {
            if name.contains(keyword) {
                let subStyle = detectSparklingSubStyle(from: name)
                return (.sparkling, subStyle)
            }
        }
        
        // Fortified indicators
        let fortifiedKeywords = ["sherry", "port", "porto", "madeira", "vermouth", "marsala"]
        for keyword in fortifiedKeywords {
            if name.contains(keyword) {
                let subStyle = detectFortifiedSubStyle(from: name)
                return (.fortified, subStyle)
            }
        }
        
        // Dessert wine indicators
        let dessertKeywords = ["sauternes", "barsac", "tokaji", "eiswein", "ice wine", 
                               "late harvest", "vendange tardive", "trockenbeerenauslese", 
                               "beerenauslese", "vin santo", "passito"]
        for keyword in dessertKeywords {
            if name.contains(keyword) {
                let subStyle = detectDessertSubStyle(from: name)
                return (.dessert, subStyle)
            }
        }
        
        // Orange wine indicators
        if name.contains("orange") || name.contains("skin contact") || name.contains("amber") {
            return (.orange, .skinContact)
        }
        
        // Rosé indicators
        if name.contains("rosé") || name.contains("rose") || name.contains("rosato") || name.contains("rosado") {
            return (.rose, .paleRose) // Default to pale, can be refined
        }
        
        return nil
    }
    
    // MARK: - Region-Based Detection
    
    private static func detectFromRegion(_ region: String) -> (WineColor, WineSubStyle?)? {
        let lowerRegion = region.lowercased()
        
        // Champagne region = sparkling champagne
        if lowerRegion == "champagne" {
            return (.sparkling, .champagne)
        }
        
        // Specific appellations that imply a style
        let sparklingRegions = [
            "franciacorta": WineSubStyle.sparklingOther,
            "crémant": WineSubStyle.cremant,
            "cremant": WineSubStyle.cremant,
            "prosecco": WineSubStyle.prosecco,
            "valdobbiadene": WineSubStyle.prosecco,
            "cava": WineSubStyle.cava,
            "penedès": WineSubStyle.cava,
        ]
        
        for (regionKey, subStyle) in sparklingRegions {
            if lowerRegion.contains(regionKey) {
                return (.sparkling, subStyle)
            }
        }
        
        // Fortified regions
        if lowerRegion.contains("jerez") || lowerRegion.contains("sherry") {
            return (.fortified, .sherry)
        }
        if lowerRegion.contains("douro") || lowerRegion.contains("porto") {
            return (.fortified, .port)
        }
        if lowerRegion.contains("madeira") {
            return (.fortified, .madeira)
        }
        
        return nil
    }
    
    // MARK: - Grape Color Detection
    
    private static func determineGrapeColor(from grapes: [String]) -> WineColor {
        guard !grapes.isEmpty else { return .red } // Default to red
        
        var redCount = 0
        var whiteCount = 0
        
        let redGrapesLower = Grape.commonRedGrapes.map { $0.lowercased() }
        let whiteGrapesLower = Grape.commonWhiteGrapes.map { $0.lowercased() }
        
        for grape in grapes {
            let lowerGrape = grape.lowercased()
            if redGrapesLower.contains(where: { lowerGrape.contains($0) || $0.contains(lowerGrape) }) {
                redCount += 1
            } else if whiteGrapesLower.contains(where: { lowerGrape.contains($0) || $0.contains(lowerGrape) }) {
                whiteCount += 1
            }
        }
        
        if whiteCount > redCount {
            return .white
        } else if redCount > 0 {
            return .red
        }
        
        return .red // Default
    }
    
    // MARK: - Sub-Style Detection
    
    private static func determineSubStyle(
        baseColor: WineColor,
        grapes: [String],
        region: String?
    ) -> WineSubStyle? {
        
        switch baseColor {
        case .red:
            return determineRedSubStyle(grapes: grapes, region: region)
        case .white:
            return determineWhiteSubStyle(grapes: grapes, region: region)
        case .rose:
            return determineRoseSubStyle(region: region)
        default:
            return nil
        }
    }
    
    private static func determineRedSubStyle(grapes: [String], region: String?) -> WineSubStyle {
        let lowerGrapes = grapes.map { $0.lowercased() }
        let lowerRegion = region?.lowercased()
        
        // Light reds
        let lightRedGrapes = ["pinot noir", "gamay", "barbera"]
        if lowerGrapes.contains(where: { grape in lightRedGrapes.contains(where: { $0.contains(grape) || grape.contains($0) }) }) {
            return .lightRed
        }
        
        // Light red regions
        let lightRedRegions = ["burgundy", "bourgogne", "beaujolais", "loire"]
        if let region = lowerRegion, lightRedRegions.contains(where: { region.contains($0) }) {
            return .lightRed
        }
        
        // Full-bodied reds
        let fullBodyGrapes = ["cabernet sauvignon", "syrah", "shiraz", "nebbiolo", "malbec", "petite sirah"]
        if lowerGrapes.contains(where: { grape in fullBodyGrapes.contains(where: { $0.contains(grape) || grape.contains($0) }) }) {
            return .fullBodiedRed
        }
        
        // Full-bodied regions
        let fullBodyRegions = ["barossa", "napa", "bordeaux", "priorat", "barolo", "barbaresco"]
        if let region = lowerRegion, fullBodyRegions.contains(where: { region.contains($0) }) {
            return .fullBodiedRed
        }
        
        // Default to medium
        return .mediumRed
    }
    
    private static func determineWhiteSubStyle(grapes: [String], region: String?) -> WineSubStyle {
        let lowerGrapes = grapes.map { $0.lowercased() }
        let lowerRegion = region?.lowercased()
        
        // Aromatic whites
        let aromaticGrapes = ["riesling", "gewürztraminer", "gewurztraminer", "muscat", "moscato", 
                              "torrontés", "viognier"]
        if lowerGrapes.contains(where: { grape in aromaticGrapes.contains(where: { $0.contains(grape) || grape.contains($0) }) }) {
            return .aromaticWhite
        }
        
        // Aromatic regions
        let aromaticRegions = ["alsace", "mosel", "rheingau"]
        if let region = lowerRegion, aromaticRegions.contains(where: { region.contains($0) }) {
            return .aromaticWhite
        }
        
        // Full-bodied whites
        let fullBodyGrapes = ["chardonnay"]
        let fullBodyRegions = ["meursault", "puligny", "chassagne", "montrachet"]
        
        if lowerGrapes.contains(where: { grape in fullBodyGrapes.contains(where: { grape.contains($0) }) }) {
            if let region = lowerRegion, fullBodyRegions.contains(where: { region.contains($0) }) {
                return .fullBodiedWhite
            }
        }
        
        // Light & crisp whites
        let crispGrapes = ["muscadet", "picpoul", "albariño", "albarino", "vermentino", "pinot grigio"]
        if lowerGrapes.contains(where: { grape in crispGrapes.contains(where: { $0.contains(grape) || grape.contains($0) }) }) {
            return .lightCrispWhite
        }
        
        // Default to light crisp
        return .lightCrispWhite
    }
    
    private static func determineRoseSubStyle(region: String?) -> WineSubStyle {
        let lowerRegion = region?.lowercased() ?? ""
        
        // Provence = pale rosé
        if lowerRegion.contains("provence") || lowerRegion.contains("côtes de provence") {
            return .paleRose
        }
        
        // Tavel = dark rosé
        if lowerRegion.contains("tavel") {
            return .darkRose
        }
        
        // Default to pale
        return .paleRose
    }
    
    // MARK: - Specific Type Sub-Style Detection
    
    private static func detectSparklingSubStyle(from name: String) -> WineSubStyle {
        if name.contains("champagne") { return .champagne }
        if name.contains("crémant") || name.contains("cremant") { return .cremant }
        if name.contains("prosecco") { return .prosecco }
        if name.contains("cava") { return .cava }
        if name.contains("pét-nat") || name.contains("pet nat") || name.contains("petillant naturel") { return .petNat }
        return .sparklingOther
    }
    
    private static func detectFortifiedSubStyle(from name: String) -> WineSubStyle {
        if name.contains("sherry") || name.contains("fino") || name.contains("oloroso") || 
           name.contains("amontillado") || name.contains("manzanilla") { return .sherry }
        if name.contains("port") || name.contains("porto") { return .port }
        if name.contains("madeira") { return .madeira }
        if name.contains("vermouth") { return .vermouth }
        return .sherry // Default
    }
    
    private static func detectDessertSubStyle(from name: String) -> WineSubStyle {
        if name.contains("ice wine") || name.contains("eiswein") { return .iceWine }
        if name.contains("tokaji") || name.contains("sauternes") || name.contains("barsac") ||
           name.contains("trockenbeerenauslese") || name.contains("beerenauslese") { return .nobleRot }
        if name.contains("vin santo") || name.contains("passito") { return .vinSanto }
        if name.contains("late harvest") || name.contains("vendange tardive") { return .lateHarvest }
        return .lateHarvest // Default
    }
}

// MARK: - Wine Extension for Auto-Detection

extension Wine {
    /// Suggest color and sub-style based on current grapes and region
    func suggestStyle() -> (color: WineColor, subStyle: WineSubStyle?) {
        let grapeNames = grapes.map { $0.name }
        let regionName = region?.name
        
        return WineStyleDetector.detectStyle(
            grapes: grapeNames,
            region: regionName,
            wineNameHint: name
        )
    }
    
    /// Apply suggested style (updates color and subStyle)
    func applyAutoDetectedStyle() {
        let (suggestedColor, suggestedSubStyle) = suggestStyle()
        self.color = suggestedColor
        self.subStyle = suggestedSubStyle
    }
}
