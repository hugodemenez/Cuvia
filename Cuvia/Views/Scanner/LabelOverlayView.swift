//
//  LabelOverlayView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI

/// Overlay view that shows the detected label bounding box
struct LabelOverlayView: View {
    /// Normalized bounds in Vision coordinates (origin at bottom-left)
    let normalizedBounds: CGRect?
    
    /// Whether the detection is stable and ready for capture
    let isStableForCapture: Bool
    
    /// Animation state for the scanning effect
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Dimmed overlay outside the label area
                if let bounds = normalizedBounds {
                    let convertedRect = convertToSwiftUI(bounds, in: geometry.size)
                    
                    // Dimmed overlay
                    DimmingMask(cutoutRect: convertedRect)
                        .fill(.black.opacity(0.4))
                    
                    // Label bounding box
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isStableForCapture ? Color.green : Color.white,
                            lineWidth: isStableForCapture ? 4 : 2
                        )
                        .frame(width: convertedRect.width, height: convertedRect.height)
                        .position(x: convertedRect.midX, y: convertedRect.midY)
                        .animation(.easeInOut(duration: 0.2), value: isStableForCapture)
                    
                    // Corner markers
                    CornerMarkers(rect: convertedRect, isStable: isStableForCapture)
                    
                    // Scanning line animation (when not stable)
                    if !isStableForCapture {
                        ScanningLineView(rect: convertedRect, phase: animationPhase)
                    }
                    
                    // Capture ready indicator
                    if isStableForCapture {
                        CaptureReadyIndicator()
                            .position(x: convertedRect.midX, y: convertedRect.maxY + 40)
                    }
                } else {
                    // No detection - show viewfinder guide
                    ViewfinderGuide()
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: true)) {
                animationPhase = 1
            }
        }
    }
    
    /// Convert Vision coordinates (bottom-left origin) to SwiftUI coordinates (top-left origin)
    private func convertToSwiftUI(_ visionRect: CGRect, in size: CGSize) -> CGRect {
        CGRect(
            x: visionRect.origin.x * size.width,
            y: (1 - visionRect.origin.y - visionRect.height) * size.height,
            width: visionRect.width * size.width,
            height: visionRect.height * size.height
        )
    }
}

// MARK: - Supporting Views

/// Dimming mask with a cutout for the label area
struct DimmingMask: Shape {
    let cutoutRect: CGRect
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect)
        path.addRoundedRect(in: cutoutRect, cornerSize: CGSize(width: 8, height: 8))
        return path
    }
}

/// Corner markers for the detected label
struct CornerMarkers: View {
    let rect: CGRect
    let isStable: Bool
    
    private let markerLength: CGFloat = 20
    private let lineWidth: CGFloat = 3
    
    var body: some View {
        let color = isStable ? Color.green : Color.white
        
        // Top-left
        CornerMarker(corner: .topLeading, length: markerLength, lineWidth: lineWidth, color: color)
            .position(x: rect.minX, y: rect.minY)
        
        // Top-right
        CornerMarker(corner: .topTrailing, length: markerLength, lineWidth: lineWidth, color: color)
            .position(x: rect.maxX, y: rect.minY)
        
        // Bottom-left
        CornerMarker(corner: .bottomLeading, length: markerLength, lineWidth: lineWidth, color: color)
            .position(x: rect.minX, y: rect.maxY)
        
        // Bottom-right
        CornerMarker(corner: .bottomTrailing, length: markerLength, lineWidth: lineWidth, color: color)
            .position(x: rect.maxX, y: rect.maxY)
    }
}

/// Individual corner marker
struct CornerMarker: View {
    enum Corner {
        case topLeading, topTrailing, bottomLeading, bottomTrailing
    }
    
    let corner: Corner
    let length: CGFloat
    let lineWidth: CGFloat
    let color: Color
    
    var body: some View {
        ZStack {
            // Horizontal line
            Rectangle()
                .fill(color)
                .frame(width: length, height: lineWidth)
                .offset(x: horizontalOffset, y: 0)
            
            // Vertical line
            Rectangle()
                .fill(color)
                .frame(width: lineWidth, height: length)
                .offset(x: 0, y: verticalOffset)
        }
    }
    
    private var horizontalOffset: CGFloat {
        switch corner {
        case .topLeading, .bottomLeading:
            return length / 2
        case .topTrailing, .bottomTrailing:
            return -length / 2
        }
    }
    
    private var verticalOffset: CGFloat {
        switch corner {
        case .topLeading, .topTrailing:
            return length / 2
        case .bottomLeading, .bottomTrailing:
            return -length / 2
        }
    }
}

/// Animated scanning line
struct ScanningLineView: View {
    let rect: CGRect
    let phase: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [.clear, .white.opacity(0.8), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: rect.width - 16, height: 2)
            .position(
                x: rect.midX,
                y: rect.minY + 8 + (rect.height - 16) * phase
            )
    }
}

/// Visual indicator that capture is ready
struct CaptureReadyIndicator: View {
    @State private var scale: CGFloat = 1
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("Ready to capture")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                scale = 1.05
            }
        }
    }
}

/// Viewfinder guide when no label is detected
struct ViewfinderGuide: View {
    @State private var opacity: Double = 0.5
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height) * 0.7
            let rect = CGRect(
                x: (geometry.size.width - size) / 2,
                y: (geometry.size.height - size) / 2,
                width: size,
                height: size
            )
            
            ZStack {
                // Dimmed area
                DimmingMask(cutoutRect: rect)
                    .fill(.black.opacity(0.4))
                
                // Guide corners
                CornerMarkers(rect: rect, isStable: false)
                    .opacity(opacity)
                
                // Instruction text
                VStack(spacing: 12) {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.7))
                    
                    Text("Position wine label in frame")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                }
                .position(x: rect.midX, y: rect.midY)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                opacity = 0.8
            }
        }
    }
}

#Preview("No Detection") {
    ZStack {
        Color.gray
        LabelOverlayView(normalizedBounds: nil, isStableForCapture: false)
    }
    .ignoresSafeArea()
}

#Preview("Detecting") {
    ZStack {
        Color.gray
        LabelOverlayView(
            normalizedBounds: CGRect(x: 0.15, y: 0.2, width: 0.7, height: 0.5),
            isStableForCapture: false
        )
    }
    .ignoresSafeArea()
}

#Preview("Stable") {
    ZStack {
        Color.gray
        LabelOverlayView(
            normalizedBounds: CGRect(x: 0.15, y: 0.2, width: 0.7, height: 0.5),
            isStableForCapture: true
        )
    }
    .ignoresSafeArea()
}
