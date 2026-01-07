//
//  ScannerView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import PhotosUI
import UIKit

struct ScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var scanner = WineLabelScanner()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var showingImagePicker = false
    
    let onScanComplete: (ParsedWineInfo) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let image = capturedImage {
                    // Show captured image
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding()
                    
                    if scanner.isProcessing {
                        ProgressView("Analyzing label...")
                    } else if !scanner.recognizedText.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recognized Text:")
                                .font(.headline)
                            
                            ScrollView {
                                Text(scanner.recognizedText.joined(separator: "\n"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxHeight: 150)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    }
                    
                    HStack(spacing: 16) {
                        Button("Retake") {
                            capturedImage = nil
                            scanner.recognizedText = []
                        }
                        .buttonStyle(.bordered)
                        
                        Button("Use Results") {
                            let info = scanner.parseWineInfo()
                            onScanComplete(info)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(scanner.recognizedText.isEmpty)
                    }
                } else {
                    // Photo selection
                    VStack(spacing: 24) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 80))
                            .foregroundStyle(.secondary)
                        
                        Text("Scan Wine Label")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Take a photo of a wine label to automatically extract information")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                Label("Choose from Library", systemImage: "photo.on.rectangle")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            
                            Button {
                                showingImagePicker = true
                            } label: {
                                Label("Take Photo", systemImage: "camera")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.horizontal, 40)
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Scan Label")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        capturedImage = image
                        await scanner.scanImage(image)
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $capturedImage)
                    .onDisappear {
                        if let image = capturedImage {
                            Task {
                                await scanner.scanImage(image)
                            }
                        }
                    }
            }
        }
    }
}

// Simple UIImagePickerController wrapper
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    ScannerView { _ in }
}
