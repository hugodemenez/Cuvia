//
//  AddWineView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// View for manually adding a new wine to the cellar
struct AddWineView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Wine Properties
    
    @State private var name = ""
    @State private var vintage: Int?
    @State private var selectedColor: WineColor = .red
    @State private var selectedSubStyle: WineSubStyle?
    @State private var customSubStyle = ""
    @State private var alcoholContent: Double?
    
    // MARK: - Cellar Properties
    
    @State private var quantity = 1
    @State private var storageCondition: StorageCondition = .other
    @State private var storageLocation = ""
    @State private var storageNotes = ""
    
    // MARK: - Purchase Properties
    
    @State private var purchaseAmount: Decimal?
    @State private var purchaseCurrency = "EUR"
    @State private var purchaseDate = Date()
    @State private var includePurchaseDate = false
    @State private var purchaseLocation = ""
    
    // MARK: - Drinking Window
    
    @State private var drinkFrom: Int?
    @State private var drinkUntil: Int?
    
    // MARK: - Grapes
    
    @State private var grapeText = ""
    
    // MARK: - Validation
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var availableSubStyles: [WineSubStyle] {
        selectedColor.availableSubStyles
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            Form {
                wineInfoSection
                styleSection
                cellarSection
                purchaseSection
                drinkingWindowSection
            }
            .navigationTitle("Add Wine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveWine()
                    }
                    .disabled(!isValid)
                }
            }
            .onChange(of: selectedColor) { _, _ in
                // Reset sub-style when color changes
                selectedSubStyle = nil
            }
        }
    }
    
    // MARK: - Sections
    
    private var wineInfoSection: some View {
        Section("Wine Information") {
            TextField("Wine Name *", text: $name)
            
            HStack {
                Text("Vintage")
                Spacer()
                TextField("Year", value: $vintage, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
            
            TextField("Grape Varieties (comma separated)", text: $grapeText)
            
            HStack {
                Text("Alcohol %")
                Spacer()
                TextField("13.5", value: $alcoholContent, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
        }
    }
    
    private var styleSection: some View {
        Section("Style") {
            Picker("Color", selection: $selectedColor) {
                ForEach(WineColor.allCases) { color in
                    Label(color.displayName, systemImage: color.systemImage)
                        .tag(color)
                }
            }
            
            if !availableSubStyles.isEmpty {
                Picker("Sub-Style", selection: $selectedSubStyle) {
                    Text("Not specified").tag(nil as WineSubStyle?)
                    ForEach(availableSubStyles) { subStyle in
                        Text(subStyle.displayName).tag(subStyle as WineSubStyle?)
                    }
                }
            }
            
            if selectedSubStyle == .custom {
                TextField("Custom Style", text: $customSubStyle)
            }
        }
    }
    
    private var cellarSection: some View {
        Section("Cellar") {
            Stepper("Quantity: \(quantity)", value: $quantity, in: 1...99)
            
            Picker("Storage", selection: $storageCondition) {
                ForEach(StorageCondition.allCases) { condition in
                    Label(condition.displayName, systemImage: condition.systemImage)
                        .tag(condition)
                }
            }
            
            TextField("Location (optional)", text: $storageLocation)
            
            TextField("Storage Notes (optional)", text: $storageNotes, axis: .vertical)
                .lineLimit(2...4)
        }
    }
    
    private var purchaseSection: some View {
        Section("Purchase Info (Optional)") {
            HStack {
                Picker("Currency", selection: $purchaseCurrency) {
                    Text("EUR (€)").tag("EUR")
                    Text("USD ($)").tag("USD")
                    Text("GBP (£)").tag("GBP")
                    Text("CHF").tag("CHF")
                }
                .labelsHidden()
                .frame(width: 100)
                
                TextField("Price", value: $purchaseAmount, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            
            Toggle("Include Purchase Date", isOn: $includePurchaseDate)
            
            if includePurchaseDate {
                DatePicker("Date", selection: $purchaseDate, displayedComponents: .date)
            }
            
            TextField("Purchase Location", text: $purchaseLocation)
        }
    }
    
    private var drinkingWindowSection: some View {
        Section("Drinking Window (Optional)") {
            HStack {
                Text("From")
                Spacer()
                TextField("Year", value: $drinkFrom, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
            
            HStack {
                Text("To")
                Spacer()
                TextField("Year", value: $drinkUntil, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
        }
    }
    
    // MARK: - Actions
    
    private func saveWine() {
        // Create wine
        let wine = Wine(
            name: name.trimmingCharacters(in: .whitespaces),
            vintage: vintage,
            alcoholContent: alcoholContent,
            color: selectedColor,
            subStyle: selectedSubStyle,
            customSubStyle: customSubStyle.isEmpty ? nil : customSubStyle,
            scanSource: .manual
        )
        
        // Create cellar entry
        let cellarEntry = CellarEntry(
            quantity: quantity,
            storageLocation: storageLocation.isEmpty ? nil : storageLocation,
            storageCondition: storageCondition,
            storageNotes: storageNotes.isEmpty ? nil : storageNotes,
            purchaseDate: includePurchaseDate ? purchaseDate : nil,
            purchaseAmount: purchaseAmount,
            purchaseCurrency: purchaseCurrency,
            purchaseLocation: purchaseLocation.isEmpty ? nil : purchaseLocation,
            drinkFrom: drinkFrom,
            drinkUntil: drinkUntil
        )
        cellarEntry.wine = wine
        wine.cellarEntry = cellarEntry
        
        // Create grapes
        let grapeNames = grapeText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        for grapeName in grapeNames {
            // Check if grape already exists
            let descriptor = FetchDescriptor<Grape>(
                predicate: #Predicate { $0.name == grapeName }
            )
            
            if let existingGrape = try? modelContext.fetch(descriptor).first {
                wine.grapes.append(existingGrape)
            } else {
                // Create new grape
                let isRed = Grape.commonRedGrapes.contains { $0.lowercased() == grapeName.lowercased() }
                let grape = Grape(name: grapeName, color: isRed ? .red : .white)
                wine.grapes.append(grape)
                modelContext.insert(grape)
            }
        }
        
        // Insert wine and cellar entry
        modelContext.insert(wine)
        modelContext.insert(cellarEntry)
        
        dismiss()
    }
}

#Preview {
    AddWineView()
        .modelContainer(for: Wine.self, inMemory: true)
}
