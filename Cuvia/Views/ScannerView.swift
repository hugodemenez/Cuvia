//
//  ScannerView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import PhotosUI
import UIKit
import AVFoundation

/// Main scanner view with camera preview, label detection, and multi-photo flow
struct ScannerView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Services
    @State private var cameraService = CameraService()
    @State private var labelDetector = LabelDetectionService()
    @State private var labelScanner = WineLabelScanner()
    
    // Scanner state
    @State private var scannerState: ScannerState = .initializing
    @State private var frontImage: UIImage?
    @State private var backImage: UIImage?
    @State private var parsedInfo: ParsedWineInfo?
    @State private var showingPhotosPicker = false
    @State private var selectedPhoto: PhotosPickerItem?
    
    // Callbacks
    let onScanComplete: (ParsedWineInfo, UIImage?, UIImage?) -> Void
    
    var body: some View {
        NavigationStack {
            ZStack {
                switch scannerState {
                case .initializing:
                    InitializingView()
                    
                case .notAuthorized:
                    CameraNotAuthorizedView()
                    
                case .scanning:
                    ScanningView(
                        cameraService: cameraService,
                        labelDetector: labelDetector,
                        isCapturingFront: frontImage == nil,
                        onCapture: { handleCapture() },
                        onToggleFlash: { toggleFlash() },
                        onPickPhoto: { showingPhotosPicker = true }
                    )
                    
                case .processing:
                    ProcessingView()
                    
                case .backLabelPrompt:
                    if let frontImage = frontImage {
                        BackLabelPromptView(
                            frontImage: frontImage,
                            onScanBackLabel: { startBackLabelScan() },
                            onSkip: { proceedToConfirmation() }
                        )
                    }
                    
                case .confirmation:
                    if let parsedInfo = parsedInfo {
                        ScanConfirmationView(
                            image: frontImage ?? UIImage(),
                            parsedInfo: parsedInfo,
                            onConfirm: { editedInfo in finishScan(with: editedInfo) },
                            onRetake: { restartScan() },
                            onScanBackLabel: { startBackLabelScan() }
                        )
                    }
                    
                case .error(let message):
                    ErrorView(message: message, onRetry: { restartScan() })
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        cleanup()
                        dismiss()
                    }
                }
            }
            .photosPicker(isPresented: $showingPhotosPicker, selection: $selectedPhoto, matching: .images)
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    await handlePhotoSelection(newValue)
                }
            }
            .task {
                await initializeCamera()
            }
            .onDisappear {
                cleanup()
            }
        }
    }
    
    // MARK: - Navigation Title
    
    private var navigationTitle: String {
        switch scannerState {
        case .scanning:
            return frontImage == nil ? "Scan Front Label" : "Scan Back Label"
        case .backLabelPrompt:
            return "Add Back Label?"
        case .confirmation:
            return "Review Scan"
        default:
            return "Scan Wine"
        }
    }
    
    // MARK: - Camera Initialization
    
    private func initializeCamera() async {
        await cameraService.checkAuthorization()
        
        guard cameraService.isAuthorized else {
            scannerState = .notAuthorized
            return
        }
        
        do {
            try cameraService.setupSession(enableVideoOutput: true)
            setupFrameAnalysis()
            cameraService.startSession()
            scannerState = .scanning
        } catch {
            scannerState = .error("Failed to setup camera: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Frame Analysis
    
    private func setupFrameAnalysis() {
        cameraService.setFrameHandler { sampleBuffer in
            Task {
                await labelDetector.analyzeFrame(sampleBuffer)
                
                // Auto-capture when stable
                if labelDetector.isStableForCapture && scannerState == .scanning && !cameraService.isCapturing {
                    await MainActor.run {
                        handleCapture()
                    }
                }
            }
        }
    }
    
    // MARK: - Capture Handling
    
    private func handleCapture() {
        guard scannerState == .scanning else { return }
        
        Task {
            scannerState = .processing
            
            do {
                let image = try await cameraService.capturePhoto()
                await processImage(image, isBackLabel: frontImage != nil)
            } catch {
                scannerState = .error("Capture failed: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Photo Selection
    
    private func handlePhotoSelection(_ item: PhotosPickerItem?) async {
        guard let item = item else { return }
        
        scannerState = .processing
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                scannerState = .error("Failed to load selected photo")
                return
            }
            
            await processImage(image, isBackLabel: frontImage != nil)
        } catch {
            scannerState = .error("Failed to load photo: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Image Processing
    
    private func processImage(_ image: UIImage, isBackLabel: Bool) async {
        // Run OCR on the image
        await labelScanner.scanImage(image)
        
        if isBackLabel {
            backImage = image
            // Merge back label info with front label info
            let backInfo = labelScanner.parseWineInfo()
            parsedInfo = mergeWineInfo(front: parsedInfo, back: backInfo)
            proceedToConfirmation()
        } else {
            frontImage = image
            parsedInfo = labelScanner.parseWineInfo()
            
            // Go to back label prompt
            scannerState = .backLabelPrompt
        }
    }
    
    // MARK: - Info Merging
    
    private func mergeWineInfo(front: ParsedWineInfo?, back: ParsedWineInfo) -> ParsedWineInfo {
        guard var merged = front else { return back }
        
        // Prefer non-nil values from back label
        if merged.vintage == nil { merged.vintage = back.vintage }
        if merged.alcoholContent == nil { merged.alcoholContent = back.alcoholContent }
        if merged.bottleSize == nil { merged.bottleSize = back.bottleSize }
        if merged.region == nil { merged.region = back.region }
        if merged.country == nil { merged.country = back.country }
        if merged.producer == nil { merged.producer = back.producer }
        if merged.appellation == nil { merged.appellation = back.appellation }
        
        // Merge grape varieties
        let allGrapes = Set(merged.grapeVarieties + back.grapeVarieties)
        merged.grapeVarieties = Array(allGrapes)
        
        return merged
    }
    
    // MARK: - State Transitions
    
    private func startBackLabelScan() {
        labelDetector.reset()
        scannerState = .scanning
    }
    
    private func proceedToConfirmation() {
        cameraService.stopSession()
        scannerState = .confirmation
    }
    
    private func restartScan() {
        frontImage = nil
        backImage = nil
        parsedInfo = nil
        labelDetector.reset()
        cameraService.startSession()
        scannerState = .scanning
    }
    
    private func finishScan(with editedInfo: ParsedWineInfo) {
        onScanComplete(editedInfo, frontImage, backImage)
        dismiss()
    }
    
    private func cleanup() {
        cameraService.cleanup()
    }
    
    // MARK: - Flash
    
    private func toggleFlash() {
        cameraService.flashMode = cameraService.flashMode == .off ? .auto : .off
    }
}

// MARK: - Scanner State

enum ScannerState: Equatable {
    case initializing
    case notAuthorized
    case scanning
    case processing
    case backLabelPrompt
    case confirmation
    case error(String)
}

// MARK: - Supporting Views

private struct InitializingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Initializing camera...")
                .foregroundStyle(.secondary)
        }
    }
}

private struct CameraNotAuthorizedView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "camera.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("Camera Access Required")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Cuvia needs camera access to scan wine labels. Please enable camera access in Settings.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

private struct ProcessingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Processing label...")
                .foregroundStyle(.secondary)
        }
    }
}

private struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            
            Text("Something went wrong")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Try Again") {
                onRetry()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - Scanning View

private struct ScanningView: View {
    let cameraService: CameraService
    let labelDetector: LabelDetectionService
    let isCapturingFront: Bool
    let onCapture: () -> Void
    let onToggleFlash: () -> Void
    let onPickPhoto: () -> Void
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Camera preview
                if let session = cameraService.session {
                    CameraPreviewView(session: session)
                        .ignoresSafeArea()
                }
                
                // Label overlay
                LabelOverlayView(
                    normalizedBounds: labelDetector.detectedLabelBounds,
                    isStableForCapture: labelDetector.isStableForCapture
                )
                .ignoresSafeArea()
                
                // Controls overlay
                VStack {
                    // Top bar with flash toggle
                    HStack {
                        Spacer()
                        
                        Button {
                            onToggleFlash()
                        } label: {
                            Image(systemName: cameraService.flashMode == .off ? "bolt.slash" : "bolt.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .padding(12)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Instruction text
                    Text(isCapturingFront ? "Position the front label in the frame" : "Now position the back label")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    
                    Spacer().frame(height: 20)
                    
                    // Bottom controls
                    HStack(spacing: 40) {
                        // Photo picker
                        Button {
                            onPickPhoto()
                        } label: {
                            Image(systemName: "photo.on.rectangle")
                                .font(.title)
                                .foregroundStyle(.white)
                                .frame(width: 50, height: 50)
                        }
                        
                        // Capture button
                        CaptureButton(
                            isCapturing: cameraService.isCapturing,
                            isReady: labelDetector.isStableForCapture,
                            onCapture: onCapture
                        )
                        
                        // Spacer for balance
                        Color.clear
                            .frame(width: 50, height: 50)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

// MARK: - Capture Button

private struct CaptureButton: View {
    let isCapturing: Bool
    let isReady: Bool
    let onCapture: () -> Void
    
    @State private var scale: CGFloat = 1
    
    var body: some View {
        Button {
            onCapture()
        } label: {
            ZStack {
                Circle()
                    .stroke(.white, lineWidth: 4)
                    .frame(width: 70, height: 70)
                
                Circle()
                    .fill(isReady ? .green : .white)
                    .frame(width: 58, height: 58)
                    .scaleEffect(scale)
                
                if isCapturing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .black))
                }
            }
        }
        .disabled(isCapturing)
        .onChange(of: isReady) { _, ready in
            if ready {
                withAnimation(.easeInOut(duration: 0.3)) {
                    scale = 1.1
                }
            } else {
                withAnimation(.easeInOut(duration: 0.2)) {
                    scale = 1.0
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ScannerView { info, front, back in
        print("Scanned: \(info.summary)")
    }
}
