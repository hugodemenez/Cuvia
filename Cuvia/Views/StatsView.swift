//
//  StatsView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// Collection statistics view
struct StatsView: View {
    @Query private var wines: [Wine]
    @AppStorage("baseCurrency") private var baseCurrency = "EUR"
    
    // MARK: - Computed Stats
    
    var totalBottles: Int {
        wines.reduce(0) { $0 + $1.quantity }
    }
    
    var totalValue: Decimal {
        wines.reduce(Decimal.zero) { sum, wine in
            if let entry = wine.cellarEntry, let amount = entry.purchaseAmount {
                // TODO: Currency conversion when currencies differ
                return sum + amount * Decimal(entry.quantity)
            }
            return sum
        }
    }
    
    var winesByColor: [(WineColor, Int)] {
        var counts: [WineColor: Int] = [:]
        for wine in wines {
            counts[wine.color, default: 0] += wine.quantity
        }
        return counts.sorted { $0.value > $1.value }
    }
    
    var uniqueRegions: Int {
        Set(wines.compactMap { $0.region?.name }).count
    }
    
    var uniqueProducers: Int {
        Set(wines.compactMap { $0.producer?.name }).count
    }
    
    var uniqueGrapes: Int {
        Set(wines.flatMap { $0.grapes.map { $0.name } }).count
    }
    
    var oldestVintage: Int? {
        wines.compactMap { $0.vintage }.min()
    }
    
    var newestVintage: Int? {
        wines.compactMap { $0.vintage }.max()
    }
    
    var averageRating: Double? {
        let allRatings = wines.compactMap { $0.averageRating }
        guard !allRatings.isEmpty else { return nil }
        return allRatings.reduce(0, +) / Double(allRatings.count)
    }
    
    var readyToDrink: Int {
        wines.filter { wine in
            wine.cellarEntry?.isInDrinkingWindow ?? true
        }.count
    }
    
    // MARK: - Body
    
    var body: some View {
        List {
            overviewSection
            colorBreakdownSection
            diversitySection
            vintageSection
            ratingsSection
        }
        .navigationTitle("Statistics")
    }
    
    // MARK: - Sections
    
    private var overviewSection: some View {
        Section("Collection Overview") {
            StatRow(title: "Total Bottles", value: "\(totalBottles)", icon: "wineglass")
            StatRow(title: "Unique Wines", value: "\(wines.count)", icon: "list.bullet")
            StatRow(
                title: "Total Value",
                value: formatCurrency(totalValue),
                icon: "dollarsign.circle"
            )
            StatRow(title: "Ready to Drink", value: "\(readyToDrink)", icon: "checkmark.circle")
        }
    }
    
    private var colorBreakdownSection: some View {
        Section("By Type") {
            if winesByColor.isEmpty {
                Text("No wines yet")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(winesByColor, id: \.0) { color, count in
                    HStack {
                        Circle()
                            .fill(color.color)
                            .frame(width: 12, height: 12)
                        
                        Text(color.displayName)
                        
                        Spacer()
                        
                        Text("\(count)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
    
    private var diversitySection: some View {
        Section("Diversity") {
            StatRow(title: "Regions", value: "\(uniqueRegions)", icon: "map")
            StatRow(title: "Producers", value: "\(uniqueProducers)", icon: "building.2")
            StatRow(title: "Grape Varieties", value: "\(uniqueGrapes)", icon: "leaf")
        }
    }
    
    @ViewBuilder
    private var vintageSection: some View {
        if oldestVintage != nil || newestVintage != nil {
            Section("Vintages") {
                if let oldest = oldestVintage {
                    StatRow(title: "Oldest", value: "\(oldest)", icon: "clock.arrow.circlepath")
                }
                if let newest = newestVintage {
                    StatRow(title: "Newest", value: "\(newest)", icon: "calendar")
                }
                if let oldest = oldestVintage, let newest = newestVintage, oldest != newest {
                    StatRow(title: "Range", value: "\(newest - oldest) years", icon: "arrow.left.and.right")
                }
            }
        }
    }
    
    @ViewBuilder
    private var ratingsSection: some View {
        if let avg = averageRating {
            Section("Ratings") {
                StatRow(
                    title: "Average Rating",
                    value: String(format: "%.1f", avg),
                    icon: "star.fill"
                )
            }
        }
    }
    
    // MARK: - Helpers
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = baseCurrency
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
    }
}

// MARK: - Stat Row

struct StatRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        StatsView()
    }
    .modelContainer(for: Wine.self, inMemory: true)
}
