//
//  CellarView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// Main cellar view showing the user's wine collection
struct CellarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wine.dateAdded, order: .reverse) private var wines: [Wine]
    @State private var searchText = ""
    @State private var selectedColor: WineColor?
    @State private var showingAddWine = false
    @State private var sortOrder: SortOrder = .dateAdded
    
    enum SortOrder: String, CaseIterable {
        case dateAdded = "Date Added"
        case name = "Name"
        case vintage = "Vintage"
        case color = "Color"
    }
    
    var filteredWines: [Wine] {
        var result = wines.filter { wine in
            let matchesSearch = searchText.isEmpty || 
                wine.name.localizedCaseInsensitiveContains(searchText) ||
                (wine.producer?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            let matchesColor = selectedColor == nil || wine.color == selectedColor
            return matchesSearch && matchesColor
        }
        
        // Apply additional sorting
        switch sortOrder {
        case .dateAdded:
            break // Already sorted by query
        case .name:
            result.sort { $0.name < $1.name }
        case .vintage:
            result.sort { ($0.vintage ?? 0) > ($1.vintage ?? 0) }
        case .color:
            result.sort { $0.color.rawValue < $1.color.rawValue }
        }
        
        return result
    }
    
    /// Wines currently in cellar (quantity > 0)
    var winesInCellar: [Wine] {
        filteredWines.filter { $0.inCellar }
    }
    
    /// Total bottles in cellar
    var totalBottles: Int {
        winesInCellar.reduce(0) { $0 + $1.quantity }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if wines.isEmpty {
                    emptyStateView
                } else {
                    wineListView
                }
            }
            .navigationTitle("My Cellar")
            .navigationDestination(for: Wine.self) { wine in
                WineDetailView(wine: wine)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !wines.isEmpty {
                        Text("\(totalBottles) bottles")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    filterMenu
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddWine = true
                    } label: {
                        Label("Add Wine", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddWine) {
                AddWineView()
            }
        }
    }
    
    // MARK: - Subviews
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Wines", systemImage: "wineglass")
        } description: {
            Text("Add wines to your collection by tapping the + button or scanning a label.")
        } actions: {
            Button("Add Wine") {
                showingAddWine = true
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var wineListView: some View {
        List {
            ForEach(filteredWines) { wine in
                NavigationLink(value: wine) {
                    WineRowView(wine: wine)
                }
            }
            .onDelete(perform: deleteWines)
        }
        .searchable(text: $searchText, prompt: "Search wines or producers")
    }
    
    private var filterMenu: some View {
        Menu {
            // Color filter
            Section("Filter by Color") {
                Button {
                    selectedColor = nil
                } label: {
                    if selectedColor == nil {
                        Label("All Colors", systemImage: "checkmark")
                    } else {
                        Text("All Colors")
                    }
                }
                
                ForEach(WineColor.allCases) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        if selectedColor == color {
                            Label(color.displayName, systemImage: "checkmark")
                        } else {
                            Label(color.displayName, systemImage: color.systemImage)
                        }
                    }
                }
            }
            
            // Sort order
            Section("Sort by") {
                ForEach(SortOrder.allCases, id: \.self) { order in
                    Button {
                        sortOrder = order
                    } label: {
                        if sortOrder == order {
                            Label(order.rawValue, systemImage: "checkmark")
                        } else {
                            Text(order.rawValue)
                        }
                    }
                }
            }
        } label: {
            Label("Filter", systemImage: selectedColor == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
    }
    
    // MARK: - Actions
    
    private func deleteWines(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredWines[index])
            }
        }
    }
}

// MARK: - Wine Row View

/// A row displaying a wine in the cellar list
struct WineRowView: View {
    let wine: Wine
    
    var body: some View {
        HStack(spacing: 12) {
            // Wine color indicator
            Circle()
                .fill(wine.color.color)
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(wine.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    if wine.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                
                HStack(spacing: 8) {
                    if let vintage = wine.vintage {
                        Text(String(vintage))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let producer = wine.producer {
                        Text(producer.name)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    
                    if let subStyle = wine.subStyleDisplayName {
                        Text(subStyle)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            
            Spacer()
            
            // Quantity badge
            if wine.inCellar {
                Text("\(wine.quantity)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.tertiary)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    CellarView()
        .modelContainer(for: Wine.self, inMemory: true)
}
