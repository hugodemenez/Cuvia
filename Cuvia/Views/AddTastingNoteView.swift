//
//  AddTastingNoteView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// View for adding a tasting note to a wine
struct AddTastingNoteView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let wine: Wine
    
    @State private var date = Date()
    @State private var rating: Int = 0
    @State private var useFiveStarRating = true
    @State private var appearance = ""
    @State private var nose = ""
    @State private var palate = ""
    @State private var finish = ""
    @State private var overallNotes = ""
    @State private var pairingsText = ""
    @State private var occasion = ""
    
    var body: some View {
        NavigationStack {
            Form {
                ratingSection
                tastingSection
                overallSection
                contextSection
            }
            .navigationTitle("Add Tasting Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTastingNote()
                    }
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var ratingSection: some View {
        Section {
            DatePicker("Date", selection: $date, displayedComponents: .date)
            
            Toggle("Use 5-Star Rating", isOn: $useFiveStarRating)
            
            if useFiveStarRating {
                HStack {
                    Text("Rating")
                    Spacer()
                    StarRatingView(rating: $rating, maxRating: 5)
                }
            } else {
                HStack {
                    Text("Score")
                    Spacer()
                    TextField("0-100", value: $rating, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                    Text("/ 100")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var tastingSection: some View {
        Section("Tasting Notes") {
            TextField("Appearance (color, clarity, legs)", text: $appearance, axis: .vertical)
                .lineLimit(2...4)
            
            TextField("Nose / Aroma", text: $nose, axis: .vertical)
                .lineLimit(2...4)
            
            TextField("Palate / Taste", text: $palate, axis: .vertical)
                .lineLimit(2...4)
            
            TextField("Finish", text: $finish, axis: .vertical)
                .lineLimit(2...4)
        }
    }
    
    private var overallSection: some View {
        Section("Overall Impression") {
            TextEditor(text: $overallNotes)
                .frame(minHeight: 80)
        }
    }
    
    private var contextSection: some View {
        Section("Context (Optional)") {
            TextField("Food Pairings (comma separated)", text: $pairingsText)
            TextField("Occasion", text: $occasion)
        }
    }
    
    // MARK: - Actions
    
    private func saveTastingNote() {
        let pairings = pairingsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let note = TastingNote(
            date: date,
            rating: rating > 0 ? rating : nil,
            appearance: appearance.isEmpty ? nil : appearance,
            nose: nose.isEmpty ? nil : nose,
            palate: palate.isEmpty ? nil : palate,
            finish: finish.isEmpty ? nil : finish,
            overallNotes: overallNotes.isEmpty ? nil : overallNotes,
            pairings: pairings,
            occasion: occasion.isEmpty ? nil : occasion
        )
        
        note.wine = wine
        wine.tastingNotes.append(note)
        modelContext.insert(note)
        
        dismiss()
    }
}

// MARK: - Star Rating View

/// Interactive star rating view
struct StarRatingView: View {
    @Binding var rating: Int
    let maxRating: Int
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .foregroundStyle(index <= rating ? .yellow : .gray)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            rating = index
                        }
                    }
            }
        }
        .font(.title3)
    }
}

#Preview {
    AddTastingNoteView(wine: Wine(name: "Test Wine"))
        .modelContainer(for: Wine.self, inMemory: true)
}
