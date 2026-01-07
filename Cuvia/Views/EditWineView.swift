//
//  EditWineView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// View for editing an existing wine
struct EditWineView: View {
    @Bindable var wine: Wine
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var grapeText: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                wineInfoSection
                styleSection
                
                if let cellarEntry = wine.cellarEntry {
                    cellarSection(cellarEntry)
                }
            }
            .navigationTitle("Edit Wine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        wine.markModified()
                        dismiss()
                    }
                }
            }
            .onAppear {
                grapeText = wine.grapesDisplayString
            }
        }
    }
    
    // MARK: - Sections
    
    private var wineInfoSection: some View {
        Section("Wine Information") {
            TextField("Wine Name", text: $wine.name)
            
            HStack {
                Text("Vintage")
                Spacer()
                TextField("Year", value: $wine.vintage, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
            
            TextField("Grape Varieties", text: $grapeText)
                .onChange(of: grapeText) { _, newValue in
                    updateGrapes(from: newValue)
                }
            
            HStack {
                Text("Alcohol %")
                Spacer()
                TextField("13.5", value: $wine.alcoholContent, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
        }
    }
    
    private var styleSection: some View {
        Section("Style") {
            Picker("Color", selection: $wine.color) {
                ForEach(WineColor.allCases) { color in
                    Label(color.displayName, systemImage: color.systemImage)
                        .tag(color)
                }
            }
            
            Picker("Sub-Style", selection: $wine.subStyle) {
                Text("Not specified").tag(nil as WineSubStyle?)
                ForEach(wine.color.availableSubStyles) { subStyle in
                    Text(subStyle.displayName).tag(subStyle as WineSubStyle?)
                }
            }
            
            if wine.subStyle == .custom {
                TextField("Custom Style", text: Binding(
                    get: { wine.customSubStyle ?? "" },
                    set: { wine.customSubStyle = $0.isEmpty ? nil : $0 }
                ))
            }
            
            Toggle("Favorite", isOn: $wine.isFavorite)
        }
    }
    
    @ViewBuilder
    private func cellarSection(_ entry: CellarEntry) -> some View {
        Section("Cellar") {
            Stepper("Quantity: \(entry.quantity)", value: Binding(
                get: { entry.quantity },
                set: { entry.quantity = max(0, $0) }
            ), in: 0...99)
            
            Picker("Storage", selection: Binding(
                get: { entry.storageCondition },
                set: { entry.storageCondition = $0 }
            )) {
                ForEach(StorageCondition.allCases) { condition in
                    Label(condition.displayName, systemImage: condition.systemImage)
                        .tag(condition)
                }
            }
            
            TextField("Location", text: Binding(
                get: { entry.storageLocation ?? "" },
                set: { entry.storageLocation = $0.isEmpty ? nil : $0 }
            ))
        }
        
        Section("Drinking Window") {
            HStack {
                Text("From")
                Spacer()
                TextField("Year", value: Binding(
                    get: { entry.drinkFrom },
                    set: { entry.drinkFrom = $0 }
                ), format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            }
            
            HStack {
                Text("To")
                Spacer()
                TextField("Year", value: Binding(
                    get: { entry.drinkUntil },
                    set: { entry.drinkUntil = $0 }
                ), format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            }
        }
        
        Section("Purchase Info") {
            HStack {
                Picker("Currency", selection: Binding(
                    get: { entry.purchaseCurrency },
                    set: { entry.purchaseCurrency = $0 }
                )) {
                    Text("EUR (€)").tag("EUR")
                    Text("USD ($)").tag("USD")
                    Text("GBP (£)").tag("GBP")
                    Text("CHF").tag("CHF")
                }
                .labelsHidden()
                .frame(width: 100)
                
                TextField("Price", value: Binding(
                    get: { entry.purchaseAmount },
                    set: { entry.purchaseAmount = $0 }
                ), format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
            }
            
            TextField("Location", text: Binding(
                get: { entry.purchaseLocation ?? "" },
                set: { entry.purchaseLocation = $0.isEmpty ? nil : $0 }
            ))
        }
    }
    
    // MARK: - Helpers
    
    private func updateGrapes(from text: String) {
        let grapeNames = text
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        // Remove grapes not in the new list
        wine.grapes.removeAll { grape in
            !grapeNames.contains { $0.lowercased() == grape.name.lowercased() }
        }
        
        // Add new grapes
        for grapeName in grapeNames {
            if !wine.grapes.contains(where: { $0.name.lowercased() == grapeName.lowercased() }) {
                // Check if grape already exists in database
                let descriptor = FetchDescriptor<Grape>(
                    predicate: #Predicate { $0.name == grapeName }
                )
                
                if let existingGrape = try? modelContext.fetch(descriptor).first {
                    wine.grapes.append(existingGrape)
                } else {
                    let isRed = Grape.commonRedGrapes.contains { $0.lowercased() == grapeName.lowercased() }
                    let grape = Grape(name: grapeName, color: isRed ? .red : .white)
                    wine.grapes.append(grape)
                    modelContext.insert(grape)
                }
            }
        }
    }
}

#Preview {
    EditWineView(wine: Wine(name: "Test Wine", vintage: 2020))
        .modelContainer(for: Wine.self, inMemory: true)
}
