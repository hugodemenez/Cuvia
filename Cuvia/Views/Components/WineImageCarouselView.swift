//
//  WineImageCarouselView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import UIKit

/// Fullscreen carousel view for browsing wine label images
struct WineImageCarouselView: View {
    let images: [UIImage]
    let labels: [LabelType]
    
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int
    
    init(images: [UIImage], labels: [LabelType], initialIndex: Int = 0) {
        self.images = images
        self.labels = labels
        _currentIndex = State(initialValue: initialIndex)
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if images.isEmpty {
                Text("No images")
                    .foregroundStyle(.white)
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: images.count > 1 ? .automatic : .never))
            }
            
            // Close button and label indicator
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }
                    .padding()
                }
                Spacer()
                
                // Label type indicator
                if !labels.isEmpty && currentIndex < labels.count {
                    Text(labels[currentIndex].displayName)
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .padding(.bottom, 32)
                }
            }
        }
        .statusBarHidden()
        .onTapGesture {
            dismiss()
        }
    }
}

#Preview {
    WineImageCarouselView(
        images: [UIImage(systemName: "wineglass")!, UIImage(systemName: "leaf")!],
        labels: [.front, .back]
    )
}
