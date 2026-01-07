//
//  SettingsView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// App settings view
struct SettingsView: View {
    @AppStorage("baseCurrency") private var baseCurrency = "EUR"
    @AppStorage("prefersFiveStarRating") private var prefersFiveStarRating = true
    @AppStorage("showDrinkingWindowAlerts") private var showDrinkingWindowAlerts = true
    @AppStorage("temperatureUnit") private var temperatureUnit = "celsius"
    
    var body: some View {
        List {
            displaySection
            notificationSection
            dataSection
            aboutSection
        }
        .navigationTitle("Settings")
    }
    
    // MARK: - Sections
    
    private var displaySection: some View {
        Section("Display") {
            Picker("Base Currency", selection: $baseCurrency) {
                Text("EUR (€)").tag("EUR")
                Text("USD ($)").tag("USD")
                Text("GBP (£)").tag("GBP")
                Text("CHF").tag("CHF")
                Text("JPY (¥)").tag("JPY")
                Text("CAD ($)").tag("CAD")
                Text("AUD ($)").tag("AUD")
            }
            
            Picker("Rating Style", selection: $prefersFiveStarRating) {
                Text("5 Stars").tag(true)
                Text("100 Points").tag(false)
            }
            
            Picker("Temperature", selection: $temperatureUnit) {
                Text("Celsius (°C)").tag("celsius")
                Text("Fahrenheit (°F)").tag("fahrenheit")
            }
        }
    }
    
    private var notificationSection: some View {
        Section("Notifications") {
            Toggle("Drinking Window Alerts", isOn: $showDrinkingWindowAlerts)
        }
    }
    
    private var dataSection: some View {
        Section("Data") {
            NavigationLink {
                ExportView()
            } label: {
                Label("Export Collection", systemImage: "square.and.arrow.up")
            }
            
            NavigationLink {
                ImportView()
            } label: {
                Label("Import Collection", systemImage: "square.and.arrow.down")
            }
        }
    }
    
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                    .foregroundStyle(.secondary)
            }
            
            HStack {
                Text("Build")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                    .foregroundStyle(.secondary)
            }
            
            Link(destination: URL(string: "https://cuvia.app/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            
            Link(destination: URL(string: "https://cuvia.app/terms")!) {
                Label("Terms of Service", systemImage: "doc.text")
            }
        }
    }
}

// MARK: - Export View

struct ExportView: View {
    @Query private var wines: [Wine]
    @State private var exportFormat: ExportFormat = .json
    @State private var isExporting = false
    
    enum ExportFormat: String, CaseIterable {
        case json = "JSON"
        case csv = "CSV"
    }
    
    var body: some View {
        List {
            Section {
                Picker("Format", selection: $exportFormat) {
                    ForEach(ExportFormat.allCases, id: \.self) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            Section {
                HStack {
                    Text("Wines")
                    Spacer()
                    Text("\(wines.count)")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Export Summary")
            }
            
            Section {
                Button {
                    exportData()
                } label: {
                    HStack {
                        Spacer()
                        Label("Export", systemImage: "square.and.arrow.up")
                        Spacer()
                    }
                }
                .disabled(wines.isEmpty)
            }
        }
        .navigationTitle("Export")
    }
    
    private func exportData() {
        // TODO: Implement export functionality
        isExporting = true
    }
}

// MARK: - Import View

struct ImportView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Import Coming Soon", systemImage: "square.and.arrow.down")
        } description: {
            Text("Import functionality will be available in a future update.")
        }
        .navigationTitle("Import")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
