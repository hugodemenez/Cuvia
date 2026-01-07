//
//  ImageCompressionService.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import UIKit
import CoreGraphics
import ImageIO

/// Service for compressing images for CloudKit sync while preserving quality
actor ImageCompressionService {
    
    // MARK: - Configuration
    
    /// Target file size for CloudKit sync (in bytes)
    /// CloudKit has a 1MB limit per asset, we target 500KB for headroom
    static let targetSyncSize: Int = 500_000
    
    /// Maximum dimension for synced images
    static let maxSyncDimension: CGFloat = 1200
    
    /// JPEG quality for synced images (0.0 - 1.0)
    static let syncQuality: CGFloat = 0.7
    
    /// Maximum dimension for display thumbnails
    static let thumbnailDimension: CGFloat = 300
    
    /// JPEG quality for thumbnails
    static let thumbnailQuality: CGFloat = 0.6
    
    // MARK: - Compression Methods
    
    /// Compress an image for CloudKit sync
    /// Returns compressed data suitable for sync (under 500KB)
    func compressForSync(_ image: UIImage) async -> Data? {
        // First, resize if needed
        let resized = resize(image, maxDimension: Self.maxSyncDimension)
        
        // Try progressive compression to hit target size
        var quality = Self.syncQuality
        var data = resized.jpegData(compressionQuality: quality)
        
        // If still too large, reduce quality progressively
        while let currentData = data, currentData.count > Self.targetSyncSize && quality > 0.3 {
            quality -= 0.1
            data = resized.jpegData(compressionQuality: quality)
        }
        
        // If still too large, resize further
        if let currentData = data, currentData.count > Self.targetSyncSize {
            let smallerDimension = Self.maxSyncDimension * 0.7
            let smaller = resize(image, maxDimension: smallerDimension)
            data = smaller.jpegData(compressionQuality: 0.5)
        }
        
        return data
    }
    
    /// Create a thumbnail for quick display
    func createThumbnail(_ image: UIImage) async -> Data? {
        let thumbnail = resize(image, maxDimension: Self.thumbnailDimension)
        return thumbnail.jpegData(compressionQuality: Self.thumbnailQuality)
    }
    
    /// Compress image data (from camera) for sync
    func compressDataForSync(_ data: Data) async -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        return await compressForSync(image)
    }
    
    /// Get the full-resolution JPEG data (for local storage)
    func fullResolutionData(_ image: UIImage, quality: CGFloat = 0.9) async -> Data? {
        return image.jpegData(compressionQuality: quality)
    }
    
    // MARK: - Resize Methods
    
    /// Resize image to fit within max dimension while preserving aspect ratio
    private func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        
        // Check if resize is needed
        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }
        
        // Calculate new size
        let ratio = min(maxDimension / size.width, maxDimension / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        
        // Use UIGraphicsImageRenderer for efficient rendering
        let renderer = UIGraphicsImageRenderer(size: newSize)
        
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
    
    /// Resize image to exact dimensions (with aspect fill and crop)
    func resizeToFill(_ image: UIImage, targetSize: CGSize) async -> UIImage {
        let size = image.size
        
        // Calculate scale and crop rect
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let scale = max(widthRatio, heightRatio)
        
        let scaledSize = CGSize(width: size.width * scale, height: size.height * scale)
        let origin = CGPoint(
            x: (targetSize.width - scaledSize.width) / 2,
            y: (targetSize.height - scaledSize.height) / 2
        )
        
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        
        return renderer.image { _ in
            image.draw(in: CGRect(origin: origin, size: scaledSize))
        }
    }
    
    // MARK: - Crop Methods
    
    /// Crop image to the given normalized rect (Vision coordinates)
    func crop(_ image: UIImage, toNormalizedRect rect: CGRect) async -> UIImage {
        let size = image.size
        
        // Convert from Vision coordinates (origin at bottom-left) to image coordinates (origin at top-left)
        let cropRect = CGRect(
            x: rect.origin.x * size.width,
            y: (1 - rect.origin.y - rect.height) * size.height,
            width: rect.width * size.width,
            height: rect.height * size.height
        )
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return image
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
    
    // MARK: - Analysis
    
    /// Get compression statistics for an image
    func getCompressionStats(original: Data, compressed: Data) -> CompressionStats {
        let ratio = compressed.count > 0 ? Double(original.count) / Double(compressed.count) : 0
        let savings = original.count - compressed.count
        let savingsPercent = original.count > 0 ? Double(savings) / Double(original.count) * 100 : 0
        
        return CompressionStats(
            originalSize: original.count,
            compressedSize: compressed.count,
            compressionRatio: ratio,
            byteSavings: savings,
            percentSavings: savingsPercent
        )
    }
}

// MARK: - Compression Stats

/// Statistics about image compression
struct CompressionStats {
    let originalSize: Int
    let compressedSize: Int
    let compressionRatio: Double
    let byteSavings: Int
    let percentSavings: Double
    
    var originalSizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(originalSize), countStyle: .file)
    }
    
    var compressedSizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(compressedSize), countStyle: .file)
    }
    
    var savingsFormatted: String {
        String(format: "%.1f%% smaller", percentSavings)
    }
}

// MARK: - UIImage Extension

extension UIImage {
    /// Convenience method to compress for sync
    func compressedForSync() async -> Data? {
        await ImageCompressionService().compressForSync(self)
    }
    
    /// Convenience method to create thumbnail
    func thumbnail() async -> Data? {
        await ImageCompressionService().createThumbnail(self)
    }
}
