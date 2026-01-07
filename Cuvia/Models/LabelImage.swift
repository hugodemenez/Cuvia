//
//  LabelImage.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import Foundation
import SwiftData
import CoreGraphics
import UIKit

/// An image of a wine label, stored for future 3D visualization
@Model
final class LabelImage {
    // MARK: - Identifiers
    
    var id: UUID = UUID()
    
    // MARK: - Image Data
    
    /// Full resolution image data (stored locally, not synced)
    var imageData: Data = Data()
    
    /// Compressed image data for CloudKit sync
    var compressedImageData: Data?
    
    // MARK: - Label Metadata
    
    /// Type of label (front or back)
    private var labelTypeRawValue: String = LabelType.front.rawValue
    
    var labelType: LabelType {
        get { LabelType(rawValue: labelTypeRawValue) ?? .front }
        set { labelTypeRawValue = newValue.rawValue }
    }
    
    /// Bounding box of the label within the image (for 3D visualizer)
    /// Stored as comma-separated values: "x,y,width,height"
    var boundingBoxString: String?
    
    /// Bounding box as CGRect
    var boundingBox: CGRect? {
        get {
            guard let string = boundingBoxString else { return nil }
            let components = string.split(separator: ",").compactMap { Double($0) }
            guard components.count == 4 else { return nil }
            return CGRect(x: components[0], y: components[1], width: components[2], height: components[3])
        }
        set {
            if let rect = newValue {
                boundingBoxString = "\(rect.origin.x),\(rect.origin.y),\(rect.size.width),\(rect.size.height)"
            } else {
                boundingBoxString = nil
            }
        }
    }
    
    // MARK: - Relationships
    
    var wine: Wine?
    
    // MARK: - Metadata
    
    var capturedAt: Date = Date()
    
    // MARK: - Initialization
    
    init(
        imageData: Data,
        labelType: LabelType = .front,
        boundingBox: CGRect? = nil,
        compressedImageData: Data? = nil
    ) {
        self.id = UUID()
        self.imageData = imageData
        self.labelTypeRawValue = labelType.rawValue
        self.compressedImageData = compressedImageData
        self.capturedAt = Date()
        
        if let rect = boundingBox {
            self.boundingBoxString = "\(rect.origin.x),\(rect.origin.y),\(rect.size.width),\(rect.size.height)"
        }
    }
    
    // MARK: - Computed Properties
    
    /// Whether compressed data is available for sync
    var hasCompressedData: Bool {
        compressedImageData != nil
    }
    
    /// Size of the original image data in bytes
    var originalDataSize: Int {
        imageData.count
    }
    
    /// Size of the compressed image data in bytes
    var compressedDataSize: Int {
        compressedImageData?.count ?? 0
    }
    
    /// Compression ratio achieved
    var compressionRatio: Double? {
        guard let compressed = compressedImageData, !imageData.isEmpty else { return nil }
        return Double(compressed.count) / Double(imageData.count)
    }
    
    /// Returns a UIImage from the stored image data
    var image: UIImage? {
        UIImage(data: imageData)
    }
}
