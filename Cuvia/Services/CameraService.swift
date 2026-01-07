//
//  CameraService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import AVFoundation
import UIKit
import SwiftUI
import CoreMedia

/// Camera service with live preview, frame analysis, and photo capture
@MainActor
@Observable
final class CameraService: NSObject {
    
    // MARK: - Published State
    
    /// Last captured image
    var capturedImage: UIImage?
    
    /// Whether camera is authorized
    var isAuthorized = false
    
    /// Whether the camera is currently running
    var isRunning = false
    
    /// Whether the camera is capturing a photo
    var isCapturing = false
    
    /// Error state
    var error: CameraError?
    
    /// Flash mode for capture
    var flashMode: AVCaptureDevice.FlashMode = .auto
    
    // MARK: - Session Access
    
    /// The capture session (for CameraPreviewView)
    var session: AVCaptureSession? {
        captureSession
    }
    
    // MARK: - Private Properties
    
    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var videoOutput: AVCaptureVideoDataOutput?
    private var captureDevice: AVCaptureDevice?
    private var continuation: CheckedContinuation<UIImage, Error>?
    
    /// Callback for each video frame (for label detection)
    private var frameHandler: ((CMSampleBuffer) -> Void)?
    
    /// Queue for video frame processing
    private let videoQueue = DispatchQueue(label: "com.cuvia.camera.video", qos: .userInteractive)
    
    // MARK: - Initialization
    
    override init() {
        super.init()
    }
    
    // MARK: - Authorization
    
    func checkAuthorization() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
        case .denied, .restricted:
            isAuthorized = false
            error = .notAuthorized
        @unknown default:
            isAuthorized = false
        }
    }
    
    // MARK: - Session Setup
    
    /// Setup the capture session with photo and video outputs
    func setupSession(enableVideoOutput: Bool = true) throws {
        let session = AVCaptureSession()
        session.beginConfiguration()
        
        // Use high quality preset for photos
        session.sessionPreset = .photo
        
        // Setup camera input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            throw CameraError.noCameraAvailable
        }
        
        captureDevice = device
        
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else {
            throw CameraError.setupFailed
        }
        session.addInput(input)
        
        // Setup photo output
        let photoOut = AVCapturePhotoOutput()
        photoOut.isHighResolutionCaptureEnabled = true
        photoOut.maxPhotoQualityPrioritization = .quality
        
        guard session.canAddOutput(photoOut) else {
            throw CameraError.setupFailed
        }
        session.addOutput(photoOut)
        photoOutput = photoOut
        
        // Setup video output for frame analysis
        if enableVideoOutput {
            let videoOut = AVCaptureVideoDataOutput()
            videoOut.setSampleBufferDelegate(self, queue: videoQueue)
            videoOut.alwaysDiscardsLateVideoFrames = true
            
            // Use BGRA for Vision framework compatibility
            videoOut.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            
            if session.canAddOutput(videoOut) {
                session.addOutput(videoOut)
                videoOutput = videoOut
            }
        }
        
        session.commitConfiguration()
        
        // Configure device for best autofocus
        try configureDevice(device)
        
        captureSession = session
    }
    
    /// Configure camera device settings
    private func configureDevice(_ device: AVCaptureDevice) throws {
        try device.lockForConfiguration()
        
        // Enable continuous autofocus
        if device.isFocusModeSupported(.continuousAutoFocus) {
            device.focusMode = .continuousAutoFocus
        }
        
        // Enable continuous auto exposure
        if device.isExposureModeSupported(.continuousAutoExposure) {
            device.exposureMode = .continuousAutoExposure
        }
        
        // Enable auto white balance
        if device.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
            device.whiteBalanceMode = .continuousAutoWhiteBalance
        }
        
        device.unlockForConfiguration()
    }
    
    // MARK: - Session Control
    
    /// Start the camera session
    func startSession() {
        guard let session = captureSession, !session.isRunning else { return }
        
        Task.detached { [weak self] in
            session.startRunning()
            await MainActor.run {
                self?.isRunning = true
            }
        }
    }
    
    /// Stop the camera session
    func stopSession() {
        guard let session = captureSession, session.isRunning else { return }
        
        Task.detached { [weak self] in
            session.stopRunning()
            await MainActor.run {
                self?.isRunning = false
            }
        }
    }
    
    // MARK: - Frame Analysis
    
    /// Set the handler for video frames (for label detection)
    func setFrameHandler(_ handler: @escaping (CMSampleBuffer) -> Void) {
        frameHandler = handler
    }
    
    /// Remove the frame handler
    func removeFrameHandler() {
        frameHandler = nil
    }
    
    // MARK: - Photo Capture
    
    /// Capture a high-resolution photo
    func capturePhoto() async throws -> UIImage {
        guard let photoOutput = photoOutput else {
            throw CameraError.setupFailed
        }
        
        isCapturing = true
        
        defer {
            Task { @MainActor in
                isCapturing = false
            }
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            
            var settings = AVCapturePhotoSettings()
            
            // Use HEIF if available for better quality/size ratio
            if photoOutput.availablePhotoCodecTypes.contains(.hevc) {
                settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.hevc])
            }
            
            settings.flashMode = flashMode
            settings.isHighResolutionPhotoEnabled = true
            settings.photoQualityPrioritization = .quality
            
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
    
    // MARK: - Focus
    
    /// Focus and expose at a specific point (normalized coordinates 0-1)
    func focusAt(point: CGPoint) {
        guard let device = captureDevice else { return }
        
        do {
            try device.lockForConfiguration()
            
            if device.isFocusPointOfInterestSupported {
                device.focusPointOfInterest = point
                device.focusMode = .autoFocus
            }
            
            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }
            
            device.unlockForConfiguration()
        } catch {
            self.error = .setupFailed
        }
    }
    
    // MARK: - Torch
    
    /// Toggle the torch (flashlight)
    func toggleTorch() {
        guard let device = captureDevice, device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = device.torchMode == .on ? .off : .on
            device.unlockForConfiguration()
        } catch {
            self.error = .setupFailed
        }
    }
    
    // MARK: - Cleanup
    
    /// Clean up resources
    func cleanup() {
        stopSession()
        frameHandler = nil
        captureSession = nil
        photoOutput = nil
        videoOutput = nil
        captureDevice = nil
        continuation = nil
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraService: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        Task { @MainActor in
            if let error = error {
                continuation?.resume(throwing: error)
                continuation = nil
                return
            }
            
            guard let data = photo.fileDataRepresentation(),
                  let image = UIImage(data: data) else {
                continuation?.resume(throwing: CameraError.captureError)
                continuation = nil
                return
            }
            
            capturedImage = image
            continuation?.resume(returning: image)
            continuation = nil
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Call the frame handler on the video queue
        Task { @MainActor [weak self] in
            self?.frameHandler?(sampleBuffer)
        }
    }
}

// MARK: - CameraError

enum CameraError: LocalizedError {
    case notAuthorized
    case noCameraAvailable
    case setupFailed
    case captureError
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Camera access not authorized. Please enable camera access in Settings."
        case .noCameraAvailable:
            return "No camera available on this device."
        case .setupFailed:
            return "Failed to setup camera. Please try again."
        case .captureError:
            return "Failed to capture photo. Please try again."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .notAuthorized:
            return "Open Settings and enable camera access for Cuvia."
        case .noCameraAvailable:
            return "This device does not have a compatible camera."
        case .setupFailed, .captureError:
            return "Try closing and reopening the scanner."
        }
    }
}
