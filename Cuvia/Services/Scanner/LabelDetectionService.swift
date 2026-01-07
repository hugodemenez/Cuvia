//
//  LabelDetectionService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import Vision
import UIKit
import CoreImage

/// Detects wine labels in camera frames for auto-capture
@MainActor
@Observable
final class LabelDetectionService {
    
    // MARK: - Published State
    
    /// Whether a label is currently detected
    var labelDetected = false
    
    /// Normalized bounding box of detected label (in Vision coordinates: origin at bottom-left)
    var detectedLabelBounds: CGRect?
    
    /// Confidence of the detection (0-1)
    var detectionConfidence: Float = 0
    
    /// Whether the label is stable enough for capture (detected for several frames)
    var isStableForCapture = false
    
    /// Error if detection fails
    var error: Error?
    
    // MARK: - Private State
    
    /// Number of consecutive frames with stable detection
    private var stableFrameCount = 0
    
    /// Required frames for stable detection (at ~30fps, this is ~0.5 seconds)
    private let requiredStableFrames = 15
    
    /// Minimum confidence threshold for detection
    private let minimumConfidence: Float = 0.7
    
    /// Last detected bounds for stability comparison
    private var lastBounds: CGRect?
    
    /// Threshold for bounds stability (normalized coordinates)
    private let boundsStabilityThreshold: CGFloat = 0.05
    
    /// Minimum label size as fraction of image (to avoid detecting tiny labels)
    private let minimumLabelSize: CGFloat = 0.1
    
    // MARK: - Detection
    
    /// Analyze a sample buffer from the camera
    func analyzeFrame(_ sampleBuffer: CMSampleBuffer) async {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        
        await analyzePixelBuffer(pixelBuffer)
    }
    
    /// Analyze a pixel buffer for label detection
    func analyzePixelBuffer(_ pixelBuffer: CVPixelBuffer) async {
        do {
            // Use rectangle detection as a proxy for label detection
            // Wine labels are typically rectangular with clear edges
            let rectangles = try await detectRectangles(in: pixelBuffer)
            
            // Also detect text regions to confirm it's likely a label
            let textRegions = try await detectTextRegions(in: pixelBuffer)
            
            // Find the best candidate label
            if let labelBounds = findBestLabelCandidate(rectangles: rectangles, textRegions: textRegions) {
                await updateDetection(bounds: labelBounds, confidence: 0.85)
            } else {
                await resetDetection()
            }
        } catch {
            self.error = error
            await resetDetection()
        }
    }
    
    /// Analyze a UIImage for label detection
    func analyzeImage(_ image: UIImage) async -> CGRect? {
        guard let cgImage = image.cgImage else { return nil }
        
        do {
            let rectangles = try await detectRectangles(in: cgImage)
            let textRegions = try await detectTextRegions(in: cgImage)
            
            if let labelBounds = findBestLabelCandidate(rectangles: rectangles, textRegions: textRegions) {
                return labelBounds
            }
        } catch {
            self.error = error
        }
        
        return nil
    }
    
    // MARK: - Rectangle Detection
    
    private func detectRectangles(in pixelBuffer: CVPixelBuffer) async throws -> [CGRect] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectRectanglesRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let rectangles = (request.results as? [VNRectangleObservation])?.map { $0.boundingBox } ?? []
                continuation.resume(returning: rectangles)
            }
            
            // Configure for label-like rectangles
            request.minimumAspectRatio = 0.3  // Labels can be tall or wide
            request.maximumAspectRatio = 3.0
            request.minimumSize = Float(minimumLabelSize)
            request.maximumObservations = 5
            request.minimumConfidence = 0.5
            
            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func detectRectangles(in cgImage: CGImage) async throws -> [CGRect] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectRectanglesRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let rectangles = (request.results as? [VNRectangleObservation])?.map { $0.boundingBox } ?? []
                continuation.resume(returning: rectangles)
            }
            
            request.minimumAspectRatio = 0.3
            request.maximumAspectRatio = 3.0
            request.minimumSize = Float(minimumLabelSize)
            request.maximumObservations = 5
            request.minimumConfidence = 0.5
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - Text Region Detection
    
    private func detectTextRegions(in pixelBuffer: CVPixelBuffer) async throws -> [CGRect] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectTextRectanglesRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let textRects = (request.results as? [VNTextObservation])?.map { $0.boundingBox } ?? []
                continuation.resume(returning: textRects)
            }
            
            request.reportCharacterBoxes = false
            
            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func detectTextRegions(in cgImage: CGImage) async throws -> [CGRect] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectTextRectanglesRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let textRects = (request.results as? [VNTextObservation])?.map { $0.boundingBox } ?? []
                continuation.resume(returning: textRects)
            }
            
            request.reportCharacterBoxes = false
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - Label Candidate Selection
    
    /// Find the best label candidate by combining rectangle and text detections
    private func findBestLabelCandidate(rectangles: [CGRect], textRegions: [CGRect]) -> CGRect? {
        // If we have text regions, find a rectangle that contains text
        if !textRegions.isEmpty {
            // First, try to find rectangles that contain multiple text regions
            let scoredRectangles = rectangles.map { rect -> (CGRect, Int) in
                let textCount = textRegions.filter { textRect in
                    rect.contains(textRect) || rect.intersects(textRect)
                }.count
                return (rect, textCount)
            }
            
            // Sort by text count and size
            let sorted = scoredRectangles.sorted { lhs, rhs in
                if lhs.1 != rhs.1 {
                    return lhs.1 > rhs.1 // More text is better
                }
                return lhs.0.area > rhs.0.area // Larger is better
            }
            
            if let best = sorted.first, best.1 > 0 {
                return best.0
            }
            
            // If no rectangle contains text, use the bounding box of all text regions
            if textRegions.count >= 2 {
                return textRegions.reduce(textRegions[0]) { $0.union($1) }
            }
        }
        
        // Fall back to the largest rectangle that meets our criteria
        return rectangles
            .filter { $0.width >= minimumLabelSize && $0.height >= minimumLabelSize }
            .max { $0.area < $1.area }
    }
    
    // MARK: - State Updates
    
    private func updateDetection(bounds: CGRect, confidence: Float) async {
        let previousBounds = detectedLabelBounds
        
        detectedLabelBounds = bounds
        detectionConfidence = confidence
        labelDetected = true
        
        // Check stability
        if let prev = previousBounds, boundsAreStable(prev, bounds) {
            stableFrameCount += 1
        } else {
            stableFrameCount = 1
        }
        
        lastBounds = bounds
        isStableForCapture = stableFrameCount >= requiredStableFrames
    }
    
    private func resetDetection() async {
        labelDetected = false
        detectedLabelBounds = nil
        detectionConfidence = 0
        stableFrameCount = 0
        isStableForCapture = false
        lastBounds = nil
    }
    
    /// Reset the service for a new scan
    func reset() {
        Task { @MainActor in
            await resetDetection()
            error = nil
        }
    }
    
    // MARK: - Stability Check
    
    private func boundsAreStable(_ previous: CGRect, _ current: CGRect) -> Bool {
        let xDiff = abs(previous.origin.x - current.origin.x)
        let yDiff = abs(previous.origin.y - current.origin.y)
        let widthDiff = abs(previous.width - current.width)
        let heightDiff = abs(previous.height - current.height)
        
        return xDiff < boundsStabilityThreshold &&
               yDiff < boundsStabilityThreshold &&
               widthDiff < boundsStabilityThreshold &&
               heightDiff < boundsStabilityThreshold
    }
}

// MARK: - CGRect Extension

private extension CGRect {
    var area: CGFloat {
        width * height
    }
}
