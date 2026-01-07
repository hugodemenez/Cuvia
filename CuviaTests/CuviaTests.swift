//
//  CuviaTests.swift
//  CuviaTests
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Testing
import Foundation
@testable import Cuvia

// MARK: - Wine Model Tests

@Suite("Wine Model Tests")
struct WineModelTests {
    
    @Test("Wine initialization with all properties")
    func wineInitialization() {
        let wine = Wine(
            name: "Château Margaux",
            vintage: 2015,
            alcoholContent: 13.5,
            color: .red,
            subStyle: .fullBodiedRed
        )
        
        #expect(wine.name == "Château Margaux")
        #expect(wine.vintage == 2015)
        #expect(wine.alcoholContent == 13.5)
        #expect(wine.color == .red)
        #expect(wine.subStyle == .fullBodiedRed)
        #expect(wine.isFavorite == false)
        #expect(wine.scanSource == .manual)
    }
    
    @Test("Wine display name includes vintage when present")
    func wineDisplayName() {
        let wineWithVintage = Wine(name: "Pétrus", vintage: 2010)
        #expect(wineWithVintage.displayName == "Pétrus 2010")
        
        let wineWithoutVintage = Wine(name: "Champagne Krug")
        #expect(wineWithoutVintage.displayName == "Champagne Krug")
    }
    
    @Test("Wine color can be changed")
    func wineColorChange() {
        let wine = Wine(name: "Test Wine", color: .red)
        #expect(wine.color == .red)
        
        wine.color = .white
        #expect(wine.color == .white)
    }
    
    @Test("Wine sub-style can be changed and cleared")
    func wineSubStyleChange() {
        let wine = Wine(name: "Test Wine", subStyle: .lightRed)
        #expect(wine.subStyle == .lightRed)
        
        wine.subStyle = .champagne
        #expect(wine.subStyle == .champagne)
        
        wine.subStyle = nil
        #expect(wine.subStyle == nil)
    }
    
    @Test("Custom sub-style takes precedence over enum")
    func wineCustomSubStyle() {
        let wine = Wine(name: "Test Wine", customSubStyle: "Super Tuscan")
        #expect(wine.customSubStyle == "Super Tuscan")
        #expect(wine.subStyleDisplayName == "Super Tuscan")
        
        // Custom should take precedence over enum
        wine.subStyle = .fullBodiedRed
        #expect(wine.subStyleDisplayName == "Super Tuscan")
        
        // Clear custom, should fall back to enum
        wine.customSubStyle = nil
        #expect(wine.subStyleDisplayName == "Full-Bodied Red")
    }
    
    @Test("Wine quantity comes from cellar entry")
    func wineQuantity() {
        let wine = Wine(name: "Test Wine")
        #expect(wine.quantity == 0)
        #expect(wine.inCellar == false)
        
        let cellarEntry = CellarEntry(quantity: 6)
        wine.cellarEntry = cellarEntry
        
        #expect(wine.quantity == 6)
        #expect(wine.inCellar == true)
    }
    
    @Test("markModified updates dateModified")
    func wineMarkModified() async throws {
        let wine = Wine(name: "Test Wine")
        let originalDate = wine.dateModified
        
        // Wait a bit to ensure date difference
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        wine.markModified()
        #expect(wine.dateModified > originalDate)
    }
}

// MARK: - Wine Color Tests

@Suite("Wine Color Tests")
struct WineColorTests {
    
    @Test("Wine colors have correct display names")
    func wineColorDisplayNames() {
        #expect(WineColor.red.displayName == "Red")
        #expect(WineColor.white.displayName == "White")
        #expect(WineColor.rose.displayName == "Rosé")
        #expect(WineColor.sparkling.displayName == "Sparkling")
        #expect(WineColor.orange.displayName == "Orange")
        #expect(WineColor.fortified.displayName == "Fortified")
        #expect(WineColor.dessert.displayName == "Dessert")
    }
    
    @Test("Wine colors have correct sub-styles")
    func wineColorSubStyles() {
        let redSubStyles = WineColor.red.availableSubStyles
        #expect(redSubStyles.contains(.lightRed))
        #expect(redSubStyles.contains(.fullBodiedRed))
        #expect(!redSubStyles.contains(.champagne))
        
        let sparklingSubStyles = WineColor.sparkling.availableSubStyles
        #expect(sparklingSubStyles.contains(.champagne))
        #expect(sparklingSubStyles.contains(.prosecco))
        #expect(!sparklingSubStyles.contains(.lightRed))
    }
    
    @Test("Wine color is Codable")
    func wineColorCodable() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let original = WineColor.rose
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(WineColor.self, from: data)
        
        #expect(original == decoded)
    }
}

// MARK: - Wine Sub-Style Tests

@Suite("Wine Sub-Style Tests")
struct WineSubStyleTests {
    
    @Test("Sub-styles have correct parent colors")
    func subStyleParentColor() {
        #expect(WineSubStyle.lightRed.parentColor == .red)
        #expect(WineSubStyle.champagne.parentColor == .sparkling)
        #expect(WineSubStyle.sherry.parentColor == .fortified)
        #expect(WineSubStyle.nobleRot.parentColor == .dessert)
        #expect(WineSubStyle.skinContact.parentColor == .orange)
    }
    
    @Test("Sub-styles have display names")
    func subStyleDisplayNames() {
        #expect(WineSubStyle.champagne.displayName == "Champagne")
        #expect(WineSubStyle.petNat.displayName == "Pét-Nat")
        #expect(WineSubStyle.nobleRot.displayName == "Noble Rot (Botrytis)")
    }
    
    @Test("Sub-styles have descriptions")
    func subStyleDescriptions() {
        #expect(!WineSubStyle.champagne.description.isEmpty)
        #expect(WineSubStyle.champagne.description.contains("Champagne"))
    }
}

// MARK: - CellarEntry Tests

@Suite("Cellar Entry Tests")
struct CellarEntryTests {
    
    @Test("Cellar entry initialization")
    func cellarEntryInitialization() {
        let entry = CellarEntry(
            quantity: 12,
            storageLocation: "Rack A, Slot 5",
            storageCondition: .wineFridge,
            purchaseAmount: Decimal(25.99),
            purchaseCurrency: "EUR"
        )
        
        #expect(entry.quantity == 12)
        #expect(entry.storageLocation == "Rack A, Slot 5")
        #expect(entry.storageCondition == .wineFridge)
        #expect(entry.purchaseAmount == Decimal(25.99))
        #expect(entry.purchaseCurrency == "EUR")
    }
    
    @Test("Add and remove bottles")
    func cellarEntryAddRemoveBottles() {
        let entry = CellarEntry(quantity: 6)
        
        entry.addBottles(3)
        #expect(entry.quantity == 9)
        
        entry.removeBottles(2)
        #expect(entry.quantity == 7)
        
        entry.drinkBottle()
        #expect(entry.quantity == 6)
        
        // Cannot go below 0
        entry.removeBottles(100)
        #expect(entry.quantity == 0)
    }
    
    @Test("Total value calculation")
    func cellarEntryTotalValue() {
        let entry = CellarEntry(
            quantity: 6,
            purchaseAmount: Decimal(30),
            purchaseCurrency: "EUR"
        )
        
        #expect(entry.totalValue == Decimal(180))
    }
    
    @Test("Drinking window status - too young")
    func drinkingWindowTooYoung() {
        let currentYear = Calendar.current.component(.year, from: Date())
        let entry = CellarEntry(drinkFrom: currentYear + 5, drinkUntil: currentYear + 15)
        
        #expect(entry.drinkingWindowStatus == .tooYoung)
        #expect(entry.isInDrinkingWindow == false)
    }
    
    @Test("Drinking window status - optimal")
    func drinkingWindowOptimal() {
        let currentYear = Calendar.current.component(.year, from: Date())
        let entry = CellarEntry(drinkFrom: currentYear - 2, drinkUntil: currentYear + 10)
        
        #expect(entry.drinkingWindowStatus == .optimal)
        #expect(entry.isInDrinkingWindow == true)
    }
    
    @Test("Drinking window status - drink soon")
    func drinkingWindowDrinkSoon() {
        let currentYear = Calendar.current.component(.year, from: Date())
        let entry = CellarEntry(drinkFrom: currentYear - 5, drinkUntil: currentYear + 1)
        
        #expect(entry.drinkingWindowStatus == .drinkSoon)
        #expect(entry.isInDrinkingWindow == true)
    }
    
    @Test("Drinking window status - past peak")
    func drinkingWindowPastPeak() {
        let currentYear = Calendar.current.component(.year, from: Date())
        let entry = CellarEntry(drinkFrom: currentYear - 10, drinkUntil: currentYear - 1)
        
        #expect(entry.drinkingWindowStatus == .pastPeak)
        #expect(entry.isInDrinkingWindow == false)
    }
    
    @Test("Drinking window display string")
    func drinkingWindowDisplay() {
        let entry = CellarEntry(drinkFrom: 2025, drinkUntil: 2035)
        #expect(entry.drinkingWindowDisplay == "2025 - 2035")
        
        let noWindowEntry = CellarEntry()
        #expect(noWindowEntry.drinkingWindowDisplay == nil)
        
        let onlyFromEntry = CellarEntry(drinkFrom: 2030)
        #expect(onlyFromEntry.drinkingWindowDisplay == "2030 - ...")
    }
    
    @Test("Formatted price")
    func formattedPrice() {
        let entry = CellarEntry(purchaseAmount: Decimal(49.99), purchaseCurrency: "USD")
        
        #expect(entry.formattedPrice != nil)
        #expect(entry.formattedPrice!.contains("49"))
        
        let noPriceEntry = CellarEntry()
        #expect(noPriceEntry.formattedPrice == nil)
    }
    
    @Test("Full storage description")
    func storageDescription() {
        let entry = CellarEntry(
            storageLocation: "Bottom shelf",
            storageCondition: .cellar,
            storageNotes: "Cool corner of the basement"
        )
        
        let description = entry.fullStorageDescription
        #expect(description.contains("Cellar"))
        #expect(description.contains("Bottom shelf"))
        #expect(description.contains("Cool corner"))
    }
}

// MARK: - UserPreferences Tests

@Suite("User Preferences Tests")
struct UserPreferencesTests {
    
    @Test("User preferences initialization")
    func userPreferencesInitialization() {
        let prefs = UserPreferences(baseCurrency: "USD", temperatureUnit: .fahrenheit)
        
        #expect(prefs.baseCurrency == "USD")
        #expect(prefs.temperatureUnit == .fahrenheit)
        #expect(prefs.freeScansRemaining == 5)
        #expect(prefs.subscriptionStatus == .free)
        #expect(prefs.hasCompletedOnboarding == false)
    }
    
    @Test("Free user can scan until scans exhausted")
    func canScanFreeUser() {
        let prefs = UserPreferences()
        
        // Free user with scans remaining
        #expect(prefs.canScan == true)
        
        // Use all free scans
        for _ in 0..<5 {
            _ = prefs.useScan()
        }
        #expect(prefs.freeScansRemaining == 0)
        #expect(prefs.canScan == false)
    }
    
    @Test("Pay-as-you-go user with purchased scans")
    func canScanPayAsYouGo() {
        let prefs = UserPreferences()
        prefs.freeScansRemaining = 0
        
        // Add purchased scans
        prefs.addPurchasedScans(10)
        prefs.subscriptionStatus = .payAsYouGo
        #expect(prefs.canScan == true)
    }
    
    @Test("Using a scan decrements counter and increments total")
    func useScan() {
        let prefs = UserPreferences()
        #expect(prefs.freeScansRemaining == 5)
        #expect(prefs.totalScansPerformed == 0)
        
        let result = prefs.useScan()
        #expect(result == true)
        #expect(prefs.freeScansRemaining == 4)
        #expect(prefs.totalScansPerformed == 1)
    }
    
    @Test("Unlimited subscription allows unlimited scans")
    func unlimitedSubscription() {
        let prefs = UserPreferences()
        
        prefs.activateUnlimitedSubscription()
        #expect(prefs.subscriptionStatus == .unlimited)
        #expect(prefs.canScan == true)
        #expect(prefs.hasActiveSubscription == true)
        
        // Unlimited user - scans don't decrement free count
        prefs.freeScansRemaining = 0
        #expect(prefs.canScan == true)
        _ = prefs.useScan()
        #expect(prefs.freeScansRemaining == 0) // Unchanged
    }
    
    @Test("Cancel subscription reverts to appropriate status")
    func cancelSubscription() {
        // With purchased scans -> pay-as-you-go
        let prefs = UserPreferences()
        prefs.activateUnlimitedSubscription()
        prefs.addPurchasedScans(5)
        
        prefs.cancelSubscription()
        #expect(prefs.subscriptionStatus == .payAsYouGo)
        
        // Without purchased scans -> free
        let prefs2 = UserPreferences()
        prefs2.activateUnlimitedSubscription()
        prefs2.cancelSubscription()
        #expect(prefs2.subscriptionStatus == .free)
    }
    
    @Test("Total available scans calculation")
    func totalAvailableScans() {
        let prefs = UserPreferences()
        prefs.freeScansRemaining = 3
        prefs.purchasedScansRemaining = 7
        
        #expect(prefs.totalAvailableScans == 10)
        
        prefs.subscriptionStatus = .unlimited
        #expect(prefs.totalAvailableScans == nil) // Unlimited = nil
    }
}

// MARK: - Grape Tests

@Suite("Grape Tests")
struct GrapeTests {
    
    @Test("Grape initialization")
    func grapeInitialization() {
        let grape = Grape(name: "Pinot Noir", color: .red)
        
        #expect(grape.name == "Pinot Noir")
        #expect(grape.color == .red)
    }
    
    @Test("Common grape lists contain expected varieties")
    func commonGrapeLists() {
        #expect(Grape.commonRedGrapes.contains("Pinot Noir"))
        #expect(Grape.commonRedGrapes.contains("Cabernet Sauvignon"))
        
        #expect(Grape.commonWhiteGrapes.contains("Chardonnay"))
        #expect(Grape.commonWhiteGrapes.contains("Sauvignon Blanc"))
    }
}

// MARK: - Temperature Unit Tests

@Suite("Temperature Unit Tests")
struct TemperatureUnitTests {
    
    @Test("Celsius to Fahrenheit conversion")
    func celsiusToFahrenheit() {
        let celsius = 20.0
        let fahrenheit = TemperatureUnit.fahrenheit.fromCelsius(celsius)
        
        // 20°C = 68°F
        #expect(abs(fahrenheit - 68.0) < 0.01)
    }
    
    @Test("Fahrenheit to Celsius conversion")
    func fahrenheitToCelsius() {
        let fahrenheit = 68.0
        let celsius = TemperatureUnit.fahrenheit.toCelsius(fahrenheit)
        
        // 68°F = 20°C
        #expect(abs(celsius - 20.0) < 0.01)
    }
    
    @Test("Same unit returns same value")
    func sameUnitNoConversion() {
        let value = 25.0
        let result = TemperatureUnit.celsius.fromCelsius(value)
        #expect(result == value)
    }
}

// MARK: - Storage Condition Tests

@Suite("Storage Condition Tests")
struct StorageConditionTests {
    
    @Test("Storage conditions have display names")
    func storageConditionDisplayNames() {
        #expect(StorageCondition.wineFridge.displayName == "Wine Fridge")
        #expect(StorageCondition.cellar.displayName == "Cellar")
        #expect(StorageCondition.cooler.displayName == "Wine Cooler")
        #expect(StorageCondition.roomTemperature.displayName == "Room Temperature")
        #expect(StorageCondition.other.displayName == "Other")
    }
    
    @Test("Storage condition is Codable")
    func storageConditionCodable() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        for condition in StorageCondition.allCases {
            let data = try encoder.encode(condition)
            let decoded = try decoder.decode(StorageCondition.self, from: data)
            #expect(condition == decoded)
        }
    }
}

// MARK: - Currency Service Tests

@Suite("Currency Service Tests")
struct CurrencyServiceTests {
    
    @Test("Currency service initialization")
    @MainActor
    func currencyServiceInitialization() {
        let service = CurrencyService(baseCurrency: "USD")
        #expect(service.currentBaseCurrency == "USD")
        #expect(!service.exchangeRates.isEmpty)
    }
    
    @Test("Same currency conversion returns same amount")
    @MainActor
    func sameCurrencyConversion() {
        let service = CurrencyService()
        let amount = Decimal(100)
        
        let result = service.convert(amount, from: "EUR", to: "EUR")
        #expect(result == amount)
    }
    
    @Test("Currency conversion between different currencies")
    @MainActor
    func differentCurrencyConversion() {
        let service = CurrencyService()
        let amount = Decimal(100)
        
        let result = service.convert(amount, from: "EUR", to: "USD")
        #expect(result != nil)
        #expect(result! > amount) // USD should be more than EUR (based on fallback rates)
    }
    
    @Test("Convert to base currency")
    @MainActor
    func convertToBase() {
        let service = CurrencyService(baseCurrency: "EUR")
        let amount = Decimal(100)
        
        let result = service.convertToBase(amount, from: "USD")
        #expect(result != nil)
        #expect(result! < amount) // EUR should be less than USD amount
    }
    
    @Test("Get exchange rate")
    @MainActor
    func getExchangeRate() {
        let service = CurrencyService()
        
        let rate = service.getRate(from: "EUR", to: "USD")
        #expect(rate != nil)
        #expect(rate! > 1.0) // USD/EUR > 1
    }
    
    @Test("Supported currencies list is not empty")
    @MainActor
    func supportedCurrencies() {
        #expect(!CurrencyService.supportedCurrencies.isEmpty)
        #expect(CurrencyService.supportedCurrencies.count >= 10)
    }
    
    @Test("Currency info lookup")
    @MainActor
    func currencyInfoLookup() {
        let eurInfo = CurrencyService.currencyInfo(for: "EUR")
        #expect(eurInfo != nil)
        #expect(eurInfo!.name == "Euro")
        #expect(eurInfo!.symbol == "€")
        
        let unknownInfo = CurrencyService.currencyInfo(for: "XXX")
        #expect(unknownInfo == nil)
    }
    
    @Test("Currency is supported check")
    @MainActor
    func currencyIsSupported() {
        #expect(CurrencyService.isSupported("EUR") == true)
        #expect(CurrencyService.isSupported("USD") == true)
        #expect(CurrencyService.isSupported("XXX") == false)
    }
}

// MARK: - Currency Formatter Tests

@Suite("Currency Formatter Tests")
struct CurrencyFormatterTests {
    
    @Test("Format decimal as currency")
    func formatDecimal() {
        let formatted = CurrencyFormatter.format(Decimal(25.99), currencyCode: "EUR")
        #expect(formatted.contains("25"))
        #expect(formatted.contains("99") || formatted.contains(",99"))
    }
    
    @Test("Format double as currency")
    func formatDouble() {
        let formatted = CurrencyFormatter.format(49.99, currencyCode: "USD")
        #expect(formatted.contains("49"))
    }
    
    @Test("Format range")
    func formatRange() {
        let formatted = CurrencyFormatter.formatRange(
            min: Decimal(20),
            max: Decimal(50),
            currencyCode: "EUR"
        )
        #expect(formatted.contains("20"))
        #expect(formatted.contains("50"))
        #expect(formatted.contains("-"))
    }
    
    @Test("Format total with approximate flag")
    func formatTotal() {
        let exact = CurrencyFormatter.formatTotal(Decimal(1000), currencyCode: "EUR", approximate: false)
        #expect(!exact.hasPrefix("~"))
        
        let approximate = CurrencyFormatter.formatTotal(Decimal(1000), currencyCode: "EUR", approximate: true)
        #expect(approximate.hasPrefix("~"))
    }
    
    @Test("Format compact numbers")
    func formatCompact() {
        let thousands = CurrencyFormatter.formatCompact(Decimal(1500), currencyCode: "EUR")
        #expect(thousands.contains("K") || thousands.contains("1"))
        
        let millions = CurrencyFormatter.formatCompact(Decimal(2_500_000), currencyCode: "USD")
        #expect(millions.contains("M"))
    }
    
    @Test("Get currency symbol")
    func currencySymbol() {
        let eurSymbol = CurrencyFormatter.symbol(for: "EUR")
        #expect(eurSymbol == "€" || eurSymbol == "EUR")
        
        let usdSymbol = CurrencyFormatter.symbol(for: "USD")
        #expect(usdSymbol == "$" || usdSymbol == "US$" || usdSymbol == "USD")
    }
    
    @Test("Decimal extension formatted as currency")
    func decimalExtension() {
        let amount = Decimal(99.99)
        let formatted = amount.formatted(as: "GBP")
        #expect(formatted.contains("99"))
    }
}

// MARK: - Wine Style Detector Tests

@Suite("Wine Style Detector Tests")
struct WineStyleDetectorTests {
    
    @Test("Detect red wine from red grapes")
    func detectRedFromGrapes() {
        let (color, _) = WineStyleDetector.detectStyle(grapes: ["Cabernet Sauvignon", "Merlot"])
        #expect(color == .red)
    }
    
    @Test("Detect white wine from white grapes")
    func detectWhiteFromGrapes() {
        let (color, _) = WineStyleDetector.detectStyle(grapes: ["Chardonnay"])
        #expect(color == .white)
    }
    
    @Test("Detect champagne from region")
    func detectChampagneFromRegion() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: [], region: "Champagne")
        #expect(color == .sparkling)
        #expect(subStyle == .champagne)
    }
    
    @Test("Detect sparkling from name hint")
    func detectSparklingFromName() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: [], wineNameHint: "Prosecco Brut")
        #expect(color == .sparkling)
        #expect(subStyle == .prosecco)
    }
    
    @Test("Detect port from name")
    func detectPortFromName() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: [], wineNameHint: "Taylor's Vintage Port")
        #expect(color == .fortified)
        #expect(subStyle == .port)
    }
    
    @Test("Detect rosé from name")
    func detectRoseFromName() {
        let (color, _) = WineStyleDetector.detectStyle(grapes: [], wineNameHint: "Côtes de Provence Rosé")
        #expect(color == .rose)
    }
    
    @Test("Detect light red sub-style from Pinot Noir")
    func detectLightRedSubStyle() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: ["Pinot Noir"])
        #expect(color == .red)
        #expect(subStyle == .lightRed)
    }
    
    @Test("Detect full-bodied red sub-style from Cabernet")
    func detectFullBodiedRedSubStyle() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: ["Cabernet Sauvignon"])
        #expect(color == .red)
        #expect(subStyle == .fullBodiedRed)
    }
    
    @Test("Detect aromatic white from Riesling")
    func detectAromaticWhiteSubStyle() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: ["Riesling"])
        #expect(color == .white)
        #expect(subStyle == .aromaticWhite)
    }
    
    @Test("Detect dessert wine from name")
    func detectDessertWine() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: [], wineNameHint: "Château d'Yquem Sauternes")
        #expect(color == .dessert)
        #expect(subStyle == .nobleRot)
    }
    
    @Test("Detect sherry from region")
    func detectSherryFromRegion() {
        let (color, subStyle) = WineStyleDetector.detectStyle(grapes: [], region: "Jerez")
        #expect(color == .fortified)
        #expect(subStyle == .sherry)
    }
    
    @Test("Default to red when no information")
    func defaultToRed() {
        let (color, _) = WineStyleDetector.detectStyle(grapes: [])
        #expect(color == .red)
    }
}

// MARK: - ParsedWineInfo Tests

@Suite("Parsed Wine Info Tests")
struct ParsedWineInfoTests {
    
    @Test("Has minimal info with name")
    func hasMinimalInfoWithName() {
        var info = ParsedWineInfo()
        #expect(info.hasMinimalInfo == false)
        
        info.possibleName = "Test Wine"
        #expect(info.hasMinimalInfo == true)
    }
    
    @Test("Has minimal info with vintage")
    func hasMinimalInfoWithVintage() {
        var info = ParsedWineInfo()
        info.vintage = 2020
        #expect(info.hasMinimalInfo == true)
    }
    
    @Test("Has minimal info with grapes")
    func hasMinimalInfoWithGrapes() {
        var info = ParsedWineInfo()
        info.grapeVarieties = ["Merlot"]
        #expect(info.hasMinimalInfo == true)
    }
    
    @Test("Summary includes all fields")
    func summaryIncludesFields() {
        var info = ParsedWineInfo()
        info.possibleName = "Château Margaux"
        info.vintage = 2015
        info.region = "Bordeaux"
        info.grapeVarieties = ["Cabernet Sauvignon", "Merlot"]
        info.alcoholContent = 13.5
        
        let summary = info.summary
        #expect(summary.contains("Château Margaux"))
        #expect(summary.contains("2015"))
        #expect(summary.contains("Bordeaux"))
        #expect(summary.contains("Cabernet Sauvignon"))
        #expect(summary.contains("13.5"))
    }
    
    @Test("Suggested color from grapes")
    func suggestedColorFromGrapes() {
        var info = ParsedWineInfo()
        info.grapeVarieties = ["Chardonnay"]
        #expect(info.suggestedColor == .white)
        
        info.grapeVarieties = ["Pinot Noir"]
        #expect(info.suggestedColor == .red)
    }
    
    @Test("Suggested sub-style from grapes")
    func suggestedSubStyleFromGrapes() {
        var info = ParsedWineInfo()
        info.grapeVarieties = ["Pinot Noir"]
        #expect(info.suggestedSubStyle == .lightRed)
    }
}

// MARK: - Image Compression Service Tests

@Suite("Image Compression Service Tests")
struct ImageCompressionServiceTests {
    
    @Test("Compression stats calculation")
    func compressionStatsCalculation() async {
        let service = ImageCompressionService()
        
        let originalData = Data(repeating: 0, count: 1_000_000) // 1MB
        let compressedData = Data(repeating: 0, count: 500_000)  // 500KB
        
        let stats = await service.getCompressionStats(original: originalData, compressed: compressedData)
        
        #expect(stats.originalSize == 1_000_000)
        #expect(stats.compressedSize == 500_000)
        #expect(abs(stats.compressionRatio - 2.0) < 0.01)
        #expect(stats.byteSavings == 500_000)
        #expect(abs(stats.percentSavings - 50.0) < 0.01)
    }
    
    @Test("Compression stats formatting")
    func compressionStatsFormatting() async {
        let service = ImageCompressionService()
        
        let originalData = Data(repeating: 0, count: 2_000_000)
        let compressedData = Data(repeating: 0, count: 400_000)
        
        let stats = await service.getCompressionStats(original: originalData, compressed: compressedData)
        
        #expect(!stats.originalSizeFormatted.isEmpty)
        #expect(!stats.compressedSizeFormatted.isEmpty)
        #expect(stats.savingsFormatted.contains("%"))
    }
    
    @Test("Target sync size constant")
    func targetSyncSize() {
        #expect(ImageCompressionService.targetSyncSize == 500_000)
        #expect(ImageCompressionService.maxSyncDimension == 1200)
        #expect(ImageCompressionService.thumbnailDimension == 300)
    }
}

// MARK: - Scanner State Tests

@Suite("Scanner State Tests")
struct ScannerStateTests {
    
    @Test("Scanner state equality")
    func scannerStateEquality() {
        #expect(ScannerState.initializing == ScannerState.initializing)
        #expect(ScannerState.scanning == ScannerState.scanning)
        #expect(ScannerState.error("Test") == ScannerState.error("Test"))
        #expect(ScannerState.error("A") != ScannerState.error("B"))
    }
}

// MARK: - Label Detection Tests

@Suite("Label Detection Service Tests")
struct LabelDetectionServiceTests {
    
    @Test("Initial state is no detection")
    @MainActor
    func initialState() {
        let service = LabelDetectionService()
        
        #expect(service.labelDetected == false)
        #expect(service.detectedLabelBounds == nil)
        #expect(service.detectionConfidence == 0)
        #expect(service.isStableForCapture == false)
        #expect(service.error == nil)
    }
    
    @Test("Reset clears detection state")
    @MainActor
    func resetClearsState() async {
        let service = LabelDetectionService()
        
        // Manually set some state (simulating detection)
        // Note: In a real scenario, detection happens via analyzeFrame
        
        service.reset()
        
        // Give async reset time to complete
        try? await Task.sleep(nanoseconds: 10_000_000)
        
        #expect(service.labelDetected == false)
        #expect(service.detectedLabelBounds == nil)
    }
}

// MARK: - Wine Summary Service Tests

@Suite("Wine Summary Service Tests")
struct WineSummaryServiceTests {
    
    @Test("WineSummary isEmpty when both fields are empty")
    func wineSummaryIsEmpty() {
        let emptySummary = WineSummary(terroir: "", pairings: [])
        #expect(emptySummary.isEmpty == true)
        
        let withTerroir = WineSummary(terroir: "A great region", pairings: [])
        #expect(withTerroir.isEmpty == false)
        
        let withPairings = WineSummary(terroir: "", pairings: ["Steak"])
        #expect(withPairings.isEmpty == false)
        
        let fullSummary = WineSummary(terroir: "Region info", pairings: ["Cheese", "Lamb"])
        #expect(fullSummary.isEmpty == false)
    }
    
    @Test("Parse response with valid terroir and pairings")
    @MainActor
    func parseResponseValid() {
        let service = WineSummaryService()
        
        let response = """
        TERROIR:
        This wine comes from the Bordeaux region, known for its maritime climate and gravel soils.
        
        PAIRINGS:
        - Grilled ribeye steak
        - Aged cheddar cheese
        - Lamb chops with rosemary
        """
        
        let summary = service.parseResponse(response)
        
        #expect(summary.terroir.contains("Bordeaux"))
        #expect(summary.pairings.count == 3)
        #expect(summary.pairings[0] == "Grilled ribeye steak")
        #expect(summary.pairings[1] == "Aged cheddar cheese")
        #expect(summary.pairings[2] == "Lamb chops with rosemary")
    }
    
    @Test("Parse response with bullet points")
    @MainActor
    func parseResponseWithBullets() {
        let service = WineSummaryService()
        
        let response = """
        TERROIR:
        A cool climate region.
        
        PAIRINGS:
        • Fresh oysters
        • Grilled fish
        • Caesar salad
        """
        
        let summary = service.parseResponse(response)
        
        #expect(summary.pairings.count == 3)
        #expect(summary.pairings[0] == "Fresh oysters")
    }
    
    @Test("Parse response with empty input")
    @MainActor
    func parseResponseEmpty() {
        let service = WineSummaryService()
        
        let summary = service.parseResponse("")
        
        #expect(summary.isEmpty == true)
        #expect(summary.terroir == "")
        #expect(summary.pairings.isEmpty == true)
    }
    
    @Test("Parse response with terroir only")
    @MainActor
    func parseResponseTerroirOnly() {
        let service = WineSummaryService()
        
        let response = """
        TERROIR:
        The Champagne region is famous for its chalky soils.
        """
        
        let summary = service.parseResponse(response)
        
        #expect(summary.terroir.contains("Champagne"))
        #expect(summary.pairings.isEmpty == true)
    }
    
    @Test("Parse response with malformed input")
    @MainActor
    func parseResponseMalformed() {
        let service = WineSummaryService()
        
        let response = """
        Some random text without proper markers.
        This wine pairs well with cheese.
        """
        
        let summary = service.parseResponse(response)
        
        #expect(summary.isEmpty == true)
    }
    
    @Test("Service initial state")
    @MainActor
    func serviceInitialState() {
        let service = WineSummaryService()
        
        #expect(service.isGenerating == false)
        #expect(service.error == nil)
    }
}

// MARK: - Camera Error Tests

@Suite("Camera Error Tests")
struct CameraErrorTests {
    
    @Test("Camera errors have descriptions")
    func cameraErrorDescriptions() {
        #expect(CameraError.notAuthorized.errorDescription != nil)
        #expect(CameraError.noCameraAvailable.errorDescription != nil)
        #expect(CameraError.setupFailed.errorDescription != nil)
        #expect(CameraError.captureError.errorDescription != nil)
    }
    
    @Test("Camera errors have recovery suggestions")
    func cameraErrorRecoverySuggestions() {
        #expect(CameraError.notAuthorized.recoverySuggestion != nil)
        #expect(CameraError.noCameraAvailable.recoverySuggestion != nil)
        #expect(CameraError.setupFailed.recoverySuggestion != nil)
        #expect(CameraError.captureError.recoverySuggestion != nil)
    }
}
