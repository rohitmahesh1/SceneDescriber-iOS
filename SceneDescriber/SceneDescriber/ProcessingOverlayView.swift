//
//  ProcessingOverlayView.swift
//  SceneDescriber
//
//  Created by Mahesh on 12/13/25.
//
import SwiftUI

struct ProcessingOverlayView: View {
    let image: UIImage?

    @State private var animateScanner = false

    var body: some View {
        ZStack {
            // Darken background
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ZStack {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 180)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
                            )
                            .overlay(
                                ScannerOverlay(isAnimating: animateScanner)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.black.opacity(0.4))
                            .frame(height: 180)
                            .overlay(
                                ScannerOverlay(isAnimating: animateScanner)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            )
                    }
                }

                Text("Analyzing your scene…")
                    .font(.headline)
                    .foregroundColor(.white)

                Text("Hold on while the AI studies the details.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)   // nice blur on iOS 15+
            )
            .shadow(radius: 20)
        }
        .onAppear {
            animateScanner = true
        }
    }
}

struct ScannerOverlay: View {
    let isAnimating: Bool
    @State private var offset: CGFloat = -1.2

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Subtle border
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)

                // Moving scan bar
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.8),
                                Color.white.opacity(0.0)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 18)
                    .offset(y: offset * geo.size.height)
                    .onAppear {
                        //guard isAnimating else { return }
                        offset = -1.2
                        withAnimation(
                            .linear(duration: 1.4)
                            .repeatForever(autoreverses: false)
                        ) {
                            offset = 1.2
                        }
                    }
            }
        }
        .allowsHitTesting(false)
    }
}

