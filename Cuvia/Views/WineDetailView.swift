//
//  WineDetailView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// Detailed view for a single wine
struct WineDetailView: View {
    @Bindable var wine: Wine
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditSheet = false
    @State private var showingAddTastingNote = false
    
    var body: some View {
        List {
            // Header Section
            headerSection
            
            // Details Section
            detailsSection
            
            // Cellar Section
            if let cellarEntry = wine.cellarEntry {
                cellarSection(cellarEntry)
            }
            
            // Tasting Notes Section
            tastingNotesSection
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    wine.isFavorite.toggle()
                } label: {
                    Image(systemName: wine.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(wine.isFavorite ? .red : .primary)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditWineView(wine: wine)
        }
        .sheet(isPresented: $showingAddTastingNote) {
            AddTastingNoteView(wine: wine)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                // Color badge and vintage
                HStack {
                    WineColorBadge(color: wine.color, subStyle: wine.subStyleDisplayName)
                    
                    Spacer()
                    
                    if let vintage = wine.vintage {
                        Text(String(vintage))
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                }
                
                // Wine name
                Text(wine.name)
                    .font(.title)
                    .fontWeight(.bold)
                
                // Producer
                if let producer = wine.producer {
                    Text(producer.name)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                
                // Region
                if let region = wine.region {
                    Label(region.fullName, systemImage: "mappin.and.ellipse")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                // Grapes
                if !wine.grapes.isEmpty {
                    Label(wine.grapesDisplayString, systemImage: "leaf")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Details Section
    
    private var detailsSection: some View {
        Section("Details") {
            if let alcohol = wine.alcoholContent {
                LabeledContent("Alcohol") {
                    Text(String(format: "%.1f%%", alcohol))
                }
            }
            
            LabeledContent("Color") {
                Text(wine.color.displayName)
            }
            
            if let subStyle = wine.subStyleDisplayName {
                LabeledContent("Style") {
                    Text(subStyle)
                }
            }
            
            LabeledContent("Added") {
                Text(wine.dateAdded, style: .date)
            }
            
            LabeledContent("Source") {
                Label(wine.scanSource.displayName, systemImage: wine.scanSource.systemImage)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Cellar Section
    
    @ViewBuilder
    private func cellarSection(_ entry: CellarEntry) -> some View {
        Section("Cellar") {
            // Quantity stepper
            LabeledContent("Quantity") {
                Stepper("\(entry.quantity)", value: Binding(
                    get: { entry.quantity },
                    set: { entry.quantity = max(0, $0) }
                ), in: 0...99)
            }
            
            // Drinking window
            if let windowDisplay = entry.drinkingWindowDisplay {
                LabeledContent("Drink Window") {
                    HStack {
                        Text(windowDisplay)
                        
                        Image(systemName: entry.drinkingWindowStatus.systemImage)
                            .foregroundStyle(drinkingWindowColor(entry.drinkingWindowStatus))
                    }
                }
            }
            
            // Storage
            if entry.storageCondition != .other || entry.storageLocation != nil {
                LabeledContent("Storage") {
                    VStack(alignment: .trailing) {
                        Text(entry.storageCondition.displayName)
                        if let location = entry.storageLocation {
                            Text(location)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            
            // Purchase info
            if let price = entry.formattedPrice {
                LabeledContent("Price") {
                    Text(price)
                }
            }
            
            if let date = entry.purchaseDate {
                LabeledContent("Purchased") {
                    Text(date, style: .date)
                }
            }
            
            // Drink button
            if entry.quantity > 0 {
                Button {
                    withAnimation {
                        entry.drinkBottle()
                    }
                } label: {
                    Label("Drink a Bottle", systemImage: "wineglass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)
            }
        }
    }
    
    // MARK: - Tasting Notes Section
    
    private var tastingNotesSection: some View {
        Section {
            if wine.tastingNotes.isEmpty {
                Button {
                    showingAddTastingNote = true
                } label: {
                    Label("Add Tasting Note", systemImage: "plus.circle")
                }
            } else {
                ForEach(wine.tastingNotes.sorted(by: { $0.date > $1.date })) { note in
                    TastingNoteRowView(note: note)
                }
                
                Button {
                    showingAddTastingNote = true
                } label: {
                    Label("Add Another Note", systemImage: "plus.circle")
                }
            }
        } header: {
            HStack {
                Text("Tasting Notes")
                Spacer()
                if let avg = wine.averageRating {
                    Text(String(format: "Avg: %.0f", avg))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func drinkingWindowColor(_ status: DrinkingWindowStatus) -> Color {
        switch status {
        case .tooYoung: return .blue
        case .optimal: return .green
        case .drinkSoon: return .orange
        case .pastPeak: return .red
        }
    }
}

// MARK: - Wine Color Badge

/// A badge displaying the wine color and optional sub-style
struct WineColorBadge: View {
    let color: WineColor
    let subStyle: String?
    
    var body: some View {
        HStack(spacing: 4) {
            Text(color.displayName)
            
            if let subStyle = subStyle {
                Text("•")
                Text(subStyle)
            }
        }
        .font(.caption)
        .fontWeight(.medium)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.color.opacity(0.2))
        .foregroundStyle(color.color)
        .clipShape(Capsule())
    }
}

// MARK: - Tasting Note Row

/// A row displaying a tasting note
struct TastingNoteRowView: View {
    let note: TastingNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if let rating = note.formattedRating {
                    Text(rating)
                        .font(.caption)
                }
            }
            
            if let overall = note.overallNotes, !overall.isEmpty {
                Text(overall)
                    .font(.body)
            }
            
            if note.hasDetails {
                VStack(alignment: .leading, spacing: 4) {
                    if let nose = note.nose {
                        Label(nose, systemImage: "nose")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let palate = note.palate {
                        Label(palate, systemImage: "mouth")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            if let occasion = note.occasion, !occasion.isEmpty {
                Text(occasion)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        WineDetailView(wine: Wine(
            name: "Château Margaux",
            vintage: 2018,
            alcoholContent: 13.5,
            color: .red,
            subStyle: .fullBodiedRed
        ))
    }
    .modelContainer(for: Wine.self, inMemory: true)
}
