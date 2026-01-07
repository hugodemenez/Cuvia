//
//  BackLabelPromptView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import UIKit

/// Prompt view after capturing front label to optionally scan back label
struct BackLabelPromptView: View {
    let frontImage: UIImage
    let onScanBackLabel: () -> Void
    let onSkip: () -> Void
    
    @State private var animateIcon = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Front label preview
            VStack(spacing: 12) {
                Image(uiImage: frontImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(radius: 4)
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.green)
                            .background(Circle().fill(.white).padding(-4))
                            .offset(x: 10, y: 10),
                        alignment: .topTrailing
                    )
                
                Text("Front Label Captured")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            // Prompt content
            VStack(spacing: 16) {
                Image(systemName: "arrow.triangle.2.circlepath.camera")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                    .rotationEffect(.degrees(animateIcon ? 10 : -10))
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: animateIcon)
                
                Text("Scan the Back Label?")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Back labels often contain additional details like grape varieties, tasting notes, and alcohol content.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 12) {
                Button {
                    onScanBackLabel()
                } label: {
                    Label("Scan Back Label", systemImage: "camera.viewfinder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                
                Button {
                    onSkip()
                } label: {
                    Text("Skip for Now")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .onAppear {
            animateIcon = true
        }
    }
}

#Preview {
    BackLabelPromptView(
        frontImage: UIImage(systemName: "photo.fill")!,
        onScanBackLabel: {},
        onSkip: {}
    )
}
