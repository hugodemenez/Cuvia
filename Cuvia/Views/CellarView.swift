//
//  CellarView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData
import PhotosUI

/// Main cellar view showing the user's wine collection
struct CellarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wine.dateAdded, order: .reverse) private var wines: [Wine]
    @State private var searchText = ""
    @State private var selectedColor: WineColor?
    @State private var sortOrder: SortOrder = .dateAdded
    
    // Add wine flow states
    @State private var showingScanner = false
    @State private var showingAddWineManual = false
    @State private var showingPhotoPicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var photoProcessingImage: UIImage?
    @State private var photoParsedInfo: ParsedWineInfo?
    @State private var showingPhotoConfirmation = false
    @State private var isProcessingPhoto = false
    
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
                ToolbarItem(placement: .navigationBarTrailing) {
                    filterMenu
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showingScanner = true
                        } label: {
                            Label("Scan Wine", systemImage: "camera.viewfinder")
                        }
                        
                        Button {
                            showingPhotoPicker = true
                        } label: {
                            Label("Detect from Picture", systemImage: "photo.on.rectangle")
                        }
                        
                        Button {
                            showingAddWineManual = true
                        } label: {
                            Label("Add Manually", systemImage: "square.and.pencil")
                        }
                    } label: {
                        Label("Add Wine", systemImage: "plus")
                    }
                }
            }
            .photosPicker(isPresented: $showingPhotoPicker, selection: $selectedPhotoItem, matching: .images)
            .sheet(isPresented: $showingScanner) {
                ScannerView { parsedInfo, frontImage, backImage in
                    saveScannedWine(parsedInfo: parsedInfo, frontImage: frontImage, backImage: backImage)
                }
            }
            .sheet(isPresented: $showingAddWineManual) {
                AddWineView()
            }
            .sheet(isPresented: $showingPhotoConfirmation) {
                if let image = photoProcessingImage, let info = photoParsedInfo {
                    NavigationStack {
                        ScanConfirmationView(
                            image: image,
                            parsedInfo: info,
                            onConfirm: { editedInfo in
                                saveScannedWine(parsedInfo: editedInfo, frontImage: image, backImage: nil)
                                showingPhotoConfirmation = false
                            },
                            onRetake: {
                                showingPhotoConfirmation = false
                                selectedPhotoItem = nil
                            },
                            onScanBackLabel: {
                                showingPhotoConfirmation = false
                                showingScanner = true
                            }
                        )
                    }
                }
            }
            .overlay {
                if isProcessingPhoto {
                    ZStack {
                        Color.black.opacity(0.4)
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.white)
                            Text("Analyzing image...")
                                .foregroundStyle(.white)
                        }
                    }
                    .ignoresSafeArea()
                }
            }
            .onChange(of: selectedPhotoItem) { _, newValue in
                guard let item = newValue else { return }
                Task {
                    await processSelectedPhoto(item)
                }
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
            Button("Scan Wine") {
                showingScanner = true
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
    
    // MARK: - Photo Processing
    
    private func processSelectedPhoto(_ item: PhotosPickerItem) async {
        await MainActor.run { isProcessingPhoto = true }
        defer { Task { @MainActor in isProcessingPhoto = false } }
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                return
            }
            
            let scanner = WineLabelScanner()
            await scanner.scanImage(image)
            let parsedInfo = scanner.parseWineInfo()
            
            await MainActor.run {
                photoProcessingImage = image
                photoParsedInfo = parsedInfo
                showingPhotoConfirmation = true
            }
        } catch {
            print("Failed to process photo: \(error)")
        }
    }
    
    private func saveScannedWine(parsedInfo: ParsedWineInfo, frontImage: UIImage?, backImage: UIImage?) {
        let wine = parsedInfo.toWine(scanSource: frontImage != nil ? .camera : .manual)
        
        // Create cellar entry
        let cellarEntry = CellarEntry(quantity: 1)
        cellarEntry.wine = wine
        wine.cellarEntry = cellarEntry
        
        // Create grapes
        for grapeName in parsedInfo.grapeVarieties {
            let descriptor = FetchDescriptor<Grape>(predicate: #Predicate { $0.name == grapeName })
            if let existing = try? modelContext.fetch(descriptor).first {
                wine.grapes.append(existing)
            } else {
                let isRed = Grape.commonRedGrapes.contains { $0.lowercased() == grapeName.lowercased() }
                let grape = Grape(name: grapeName, color: isRed ? .red : .white)
                wine.grapes.append(grape)
                modelContext.insert(grape)
            }
        }
        
        // Add label images
        if let front = frontImage, let data = front.jpegData(compressionQuality: 0.9) {
            let labelImage = LabelImage(imageData: data, labelType: .front)
            labelImage.wine = wine
            wine.labelImages.append(labelImage)
            modelContext.insert(labelImage)
        }
        if let back = backImage, let data = back.jpegData(compressionQuality: 0.9) {
            let labelImage = LabelImage(imageData: data, labelType: .back)
            labelImage.wine = wine
            wine.labelImages.append(labelImage)
            modelContext.insert(labelImage)
        }
        
        // Create region if needed
        if let regionName = parsedInfo.region {
            let descriptor = FetchDescriptor<Region>(predicate: #Predicate { $0.name == regionName })
            if let existing = try? modelContext.fetch(descriptor).first {
                wine.region = existing
            } else {
                let region = Region(name: regionName, country: parsedInfo.country ?? "")
                wine.region = region
                modelContext.insert(region)
            }
        }
        
        // Create producer if needed
        if let producerName = parsedInfo.producer {
            let descriptor = FetchDescriptor<Producer>(predicate: #Predicate { $0.name == producerName })
            if let existing = try? modelContext.fetch(descriptor).first {
                wine.producer = existing
            } else {
                let producer = Producer(name: producerName)
                wine.producer = producer
                modelContext.insert(producer)
            }
        }
        
        modelContext.insert(wine)
        modelContext.insert(cellarEntry)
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
