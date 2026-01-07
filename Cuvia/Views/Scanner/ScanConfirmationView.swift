//
//  ScanConfirmationView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import UIKit

/// View to review, edit and confirm scanned wine information
struct ScanConfirmationView: View {
    let image: UIImage
    let initialParsedInfo: ParsedWineInfo
    let onConfirm: (ParsedWineInfo) -> Void
    let onRetake: () -> Void
    let onScanBackLabel: () -> Void
    
    // Editable state
    @State private var wineName: String = ""
    @State private var vintageString: String = ""
    @State private var producer: String = ""
    @State private var region: String = ""
    @State private var country: String = ""
    @State private var grapes: String = ""
    @State private var alcoholString: String = ""
    @State private var appellation: String = ""
    @State private var selectedColor: WineColor = .red
    @State private var selectedSubStyle: WineSubStyle? = nil
    
    @State private var isProcessing = false
    
    init(image: UIImage, parsedInfo: ParsedWineInfo, onConfirm: @escaping (ParsedWineInfo) -> Void, onRetake: @escaping () -> Void, onScanBackLabel: @escaping () -> Void) {
        self.image = image
        self.initialParsedInfo = parsedInfo
        self.onConfirm = onConfirm
        self.onRetake = onRetake
        self.onScanBackLabel = onScanBackLabel
        
        // Initialize state from parsed info
        _wineName = State(initialValue: parsedInfo.possibleName ?? "")
        _vintageString = State(initialValue: parsedInfo.vintage != nil ? String(parsedInfo.vintage!) : "")
        _producer = State(initialValue: parsedInfo.producer ?? "")
        _region = State(initialValue: parsedInfo.region ?? "")
        _country = State(initialValue: parsedInfo.country ?? "")
        _grapes = State(initialValue: parsedInfo.grapeVarieties.joined(separator: ", "))
        _alcoholString = State(initialValue: parsedInfo.alcoholContent != nil ? String(format: "%.1f", parsedInfo.alcoholContent!) : "")
        _appellation = State(initialValue: parsedInfo.appellation ?? "")
        _selectedColor = State(initialValue: parsedInfo.suggestedColor)
        _selectedSubStyle = State(initialValue: parsedInfo.suggestedSubStyle)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Captured image preview
                ImagePreviewSection(image: image)
                
                // Editable information form
                EditableInfoSection(
                    wineName: $wineName,
                    vintageString: $vintageString,
                    producer: $producer,
                    region: $region,
                    country: $country,
                    grapes: $grapes,
                    alcoholString: $alcoholString,
                    appellation: $appellation,
                    selectedColor: $selectedColor,
                    selectedSubStyle: $selectedSubStyle
                )
                
                // Action buttons
                ActionButtonsSection(
                    isProcessing: isProcessing,
                    onConfirm: {
                        isProcessing = true
                        let editedInfo = buildEditedInfo()
                        onConfirm(editedInfo)
                    },
                    onRetake: onRetake,
                    onScanBackLabel: onScanBackLabel
                )
            }
            .padding()
        }
        .navigationTitle("Review Scan")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func buildEditedInfo() -> ParsedWineInfo {
        var info = ParsedWineInfo()
        info.possibleName = wineName.isEmpty ? nil : wineName
        info.vintage = Int(vintageString)
        info.producer = producer.isEmpty ? nil : producer
        info.region = region.isEmpty ? nil : region
        info.country = country.isEmpty ? nil : country
        info.grapeVarieties = grapes.isEmpty ? [] : grapes.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        info.alcoholContent = Double(alcoholString.replacingOccurrences(of: ",", with: "."))
        info.appellation = appellation.isEmpty ? nil : appellation
        // Set user-selected color and substyle
        info.overrideColor = selectedColor
        info.overrideSubStyle = selectedSubStyle
        return info
    }
}

// MARK: - Image Preview Section

private struct ImagePreviewSection: View {
    let image: UIImage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Captured Label")
                .font(.headline)
            
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Editable Info Section

private struct EditableInfoSection: View {
    @Binding var wineName: String
    @Binding var vintageString: String
    @Binding var producer: String
    @Binding var region: String
    @Binding var country: String
    @Binding var grapes: String
    @Binding var alcoholString: String
    @Binding var appellation: String
    @Binding var selectedColor: WineColor
    @Binding var selectedSubStyle: WineSubStyle?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Wine Information")
                .font(.headline)
            
            VStack(spacing: 16) {
                // Wine Name
                EditableField(label: "Wine Name", icon: "wineglass", text: $wineName, placeholder: "Enter wine name")
                
                // Vintage
                EditableField(label: "Vintage", icon: "calendar", text: $vintageString, placeholder: "e.g., 2020", keyboardType: .numberPad)
                
                // Producer
                EditableField(label: "Producer", icon: "building.2", text: $producer, placeholder: "Enter producer name")
                
                // Region & Country
                HStack(spacing: 12) {
                    EditableField(label: "Region", icon: "mappin.and.ellipse", text: $region, placeholder: "e.g., Bordeaux")
                    EditableField(label: "Country", icon: "globe", text: $country, placeholder: "e.g., France")
                }
                
                // Grapes
                EditableField(label: "Grapes", icon: "leaf", text: $grapes, placeholder: "e.g., Merlot, Cabernet")
                
                // Alcohol
                EditableField(label: "Alcohol %", icon: "drop", text: $alcoholString, placeholder: "e.g., 13.5", keyboardType: .decimalPad)
                
                // Appellation
                EditableField(label: "Appellation", icon: "seal", text: $appellation, placeholder: "e.g., AOC")
                
                Divider()
                
                // Wine Color Picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Wine Type")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WineColor.allCases) { color in
                                WineColorButton(
                                    color: color,
                                    isSelected: selectedColor == color,
                                    onTap: {
                                        selectedColor = color
                                        // Reset substyle when color changes
                                        selectedSubStyle = nil
                                    }
                                )
                            }
                        }
                    }
                }
                
                // Sub-style Picker (based on selected color)
                let subStyles = WineSubStyle.subStyles(for: selectedColor)
                if !subStyles.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Style")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(subStyles, id: \.self) { style in
                                    SubStyleButton(
                                        subStyle: style,
                                        isSelected: selectedSubStyle == style,
                                        onTap: { selectedSubStyle = style }
                                    )
                                }
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Editable Field

private struct EditableField: View {
    let label: String
    let icon: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
                
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            TextField(placeholder, text: $text)
                .textFieldStyle(.roundedBorder)
                .keyboardType(keyboardType)
        }
    }
}

// MARK: - Wine Color Button

private struct WineColorButton: View {
    let color: WineColor
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Circle()
                    .fill(colorForWineColor(color))
                    .frame(width: 12, height: 12)
                
                Text(color.displayName)
                    .font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? colorForWineColor(color).opacity(0.2) : Color(.tertiarySystemBackground))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? colorForWineColor(color) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func colorForWineColor(_ wineColor: WineColor) -> Color {
        switch wineColor {
        case .red:
            return Color(red: 0.5, green: 0.1, blue: 0.1)
        case .white:
            return Color(red: 0.9, green: 0.85, blue: 0.6)
        case .rose:
            return Color(red: 0.95, green: 0.6, blue: 0.6)
        case .sparkling:
            return Color(red: 0.95, green: 0.9, blue: 0.7)
        case .orange:
            return Color.orange
        case .fortified:
            return Color.brown
        case .dessert:
            return Color(red: 0.8, green: 0.6, blue: 0.2)
        }
    }
}

// MARK: - Sub Style Button

private struct SubStyleButton: View {
    let subStyle: WineSubStyle
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(subStyle.displayName)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor.opacity(0.2) : Color(.tertiarySystemBackground))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Action Buttons Section

private struct ActionButtonsSection: View {
    let isProcessing: Bool
    let onConfirm: () -> Void
    let onRetake: () -> Void
    let onScanBackLabel: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Primary action
            Button {
                onConfirm()
            } label: {
                if isProcessing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                } else {
                    Label("Add to Cellar", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isProcessing)
            
            // Secondary actions
            HStack(spacing: 12) {
                Button {
                    onScanBackLabel()
                } label: {
                    Label("Scan Back Label", systemImage: "arrow.triangle.2.circlepath.camera")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                Button {
                    onRetake()
                } label: {
                    Label("Retake", systemImage: "camera")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ScanConfirmationView(
            image: UIImage(systemName: "photo")!,
            parsedInfo: ParsedWineInfo(
                possibleName: "Chateau Margaux",
                vintage: 2018,
                alcoholContent: 13.5,
                region: "Bordeaux",
                country: "France",
                grapeVarieties: ["Cabernet Sauvignon", "Merlot"],
                producer: "Chateau Margaux",
                appellation: "AOC"
            ),
            onConfirm: { _ in },
            onRetake: {},
            onScanBackLabel: {}
        )
    }
}

#Preview("No Info") {
    NavigationStack {
        ScanConfirmationView(
            image: UIImage(systemName: "photo")!,
            parsedInfo: ParsedWineInfo(),
            onConfirm: { _ in },
            onRetake: {},
            onScanBackLabel: {}
        )
    }
}
