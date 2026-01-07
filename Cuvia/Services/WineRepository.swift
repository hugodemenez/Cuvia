//
//  WineRepository.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData

// MARK: - Wine Repository Protocol

protocol WineRepositoryProtocol {
    func fetchAllWines() async throws -> [Wine]
    func fetchWine(by id: UUID) async throws -> Wine?
    func addWine(_ wine: Wine) async throws
    func deleteWine(_ wine: Wine) async throws
    func updateWine(_ wine: Wine) async throws
    func searchWines(query: String) async throws -> [Wine]
    func fetchWinesByColor(_ color: WineColor) async throws -> [Wine]
    func fetchFavorites() async throws -> [Wine]
}

// MARK: - Wine Repository Implementation

@MainActor
final class WineRepository: WineRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllWines() async throws -> [Wine] {
        let descriptor = FetchDescriptor<Wine>(
            sortBy: [SortDescriptor(\.dateAdded, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchWine(by id: UUID) async throws -> Wine? {
        let descriptor = FetchDescriptor<Wine>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func addWine(_ wine: Wine) async throws {
        modelContext.insert(wine)
        try modelContext.save()
    }
    
    func deleteWine(_ wine: Wine) async throws {
        modelContext.delete(wine)
        try modelContext.save()
    }
    
    func updateWine(_ wine: Wine) async throws {
        wine.markModified()
        try modelContext.save()
    }
    
    func searchWines(query: String) async throws -> [Wine] {
        let descriptor = FetchDescriptor<Wine>(
            predicate: #Predicate<Wine> { wine in
                wine.name.localizedStandardContains(query)
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchWinesByColor(_ color: WineColor) async throws -> [Wine] {
        let colorRaw = color.rawValue
        let descriptor = FetchDescriptor<Wine>(
            predicate: #Predicate<Wine> { wine in
                wine.colorRawValue == colorRaw
            },
            sortBy: [SortDescriptor(\.dateAdded, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchFavorites() async throws -> [Wine] {
        let descriptor = FetchDescriptor<Wine>(
            predicate: #Predicate { $0.isFavorite == true },
            sortBy: [SortDescriptor(\.dateAdded, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchWinesInDrinkingWindow() async throws -> [Wine] {
        let wines = try await fetchAllWines()
        return wines.filter { $0.cellarEntry?.isInDrinkingWindow ?? false }
    }
}

// MARK: - Producer Repository

protocol ProducerRepositoryProtocol {
    func fetchAllProducers() async throws -> [Producer]
    func findOrCreateProducer(name: String, country: String?) async throws -> Producer
    func deleteProducer(_ producer: Producer) async throws
}

@MainActor
final class ProducerRepository: ProducerRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllProducers() async throws -> [Producer] {
        let descriptor = FetchDescriptor<Producer>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func findOrCreateProducer(name: String, country: String?) async throws -> Producer {
        let descriptor = FetchDescriptor<Producer>(
            predicate: #Predicate { $0.name == name }
        )
        
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        
        let producer = Producer(name: name, country: country)
        modelContext.insert(producer)
        try modelContext.save()
        return producer
    }
    
    func deleteProducer(_ producer: Producer) async throws {
        modelContext.delete(producer)
        try modelContext.save()
    }
}

// MARK: - Region Repository

protocol RegionRepositoryProtocol {
    func fetchAllRegions() async throws -> [Region]
    func findOrCreateRegion(name: String, country: String) async throws -> Region
}

@MainActor
final class RegionRepository: RegionRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllRegions() async throws -> [Region] {
        let descriptor = FetchDescriptor<Region>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func findOrCreateRegion(name: String, country: String) async throws -> Region {
        let descriptor = FetchDescriptor<Region>(
            predicate: #Predicate { $0.name == name && $0.country == country }
        )
        
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        
        let region = Region(name: name, country: country)
        modelContext.insert(region)
        try modelContext.save()
        return region
    }
}

// MARK: - Grape Repository

protocol GrapeRepositoryProtocol {
    func fetchAllGrapes() async throws -> [Grape]
    func findOrCreateGrape(name: String) async throws -> Grape
}

@MainActor
final class GrapeRepository: GrapeRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllGrapes() async throws -> [Grape] {
        let descriptor = FetchDescriptor<Grape>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func findOrCreateGrape(name: String) async throws -> Grape {
        let descriptor = FetchDescriptor<Grape>(
            predicate: #Predicate { $0.name == name }
        )
        
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        
        // Determine grape color from common lists
        let isRed = Grape.commonRedGrapes.contains { $0.lowercased() == name.lowercased() }
        let grape = Grape(name: name, color: isRed ? .red : .white)
        modelContext.insert(grape)
        try modelContext.save()
        return grape
    }
}

// MARK: - User Preferences Repository

@MainActor
final class UserPreferencesRepository {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func getPreferences() async throws -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        
        // Create default preferences
        let preferences = UserPreferences()
        modelContext.insert(preferences)
        try modelContext.save()
        return preferences
    }
    
    func canPerformScan() async throws -> Bool {
        let preferences = try await getPreferences()
        return preferences.canScan
    }
    
    func useScan() async throws -> Bool {
        let preferences = try await getPreferences()
        let result = preferences.useScan()
        if result {
            try modelContext.save()
        }
        return result
    }
}
