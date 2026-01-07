//
//  CameraService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import AVFoundation
import UIKit
import SwiftUI

@MainActor
@Observable
final class CameraService: NSObject {
    var capturedImage: UIImage?
    var isAuthorized = false
    var error: CameraError?
    
    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var continuation: CheckedContinuation<UIImage, Error>?
    
    override init() {
        super.init()
    }
    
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
    
    func setupSession() throws {
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            throw CameraError.noCameraAvailable
        }
        
        let input = try AVCaptureDeviceInput(device: device)
        
        guard session.canAddInput(input) else {
            throw CameraError.setupFailed
        }
        session.addInput(input)
        
        let output = AVCapturePhotoOutput()
        guard session.canAddOutput(output) else {
            throw CameraError.setupFailed
        }
        session.addOutput(output)
        
        self.captureSession = session
        self.photoOutput = output
    }
    
    func startSession() {
        guard let session = captureSession else { return }
        Task.detached {
            session.startRunning()
        }
    }
    
    func stopSession() {
        guard let session = captureSession else { return }
        Task.detached {
            session.stopRunning()
        }
    }
    
    func capturePhoto() async throws -> UIImage {
        guard let photoOutput = photoOutput else {
            throw CameraError.setupFailed
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            
            let settings = AVCapturePhotoSettings()
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
    
    var previewLayer: AVCaptureVideoPreviewLayer? {
        guard let session = captureSession else { return nil }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        return layer
    }
}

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

enum CameraError: LocalizedError {
    case notAuthorized
    case noCameraAvailable
    case setupFailed
    case captureError
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Camera access not authorized"
        case .noCameraAvailable:
            return "No camera available"
        case .setupFailed:
            return "Failed to setup camera"
        case .captureError:
            return "Failed to capture photo"
        }
    }
}
