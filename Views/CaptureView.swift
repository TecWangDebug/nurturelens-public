//
//  CaptureView.swift
//  NurtureLens
//
//  Main camera interface for BabySense AI analysis
//

import SwiftUI
import AVFoundation

struct CaptureView: View {
    @State private var capturedImage: UIImage?
    @State private var isAnalyzing = false
    @State private var analysisResult: String?

    var body: some View {
        NavigationStack {
            ZStack {
                // Camera preview placeholder
                Color.black
                    .ignoresSafeArea()

                VStack {
                    Spacer()

                    // BabySense badge
                    HStack {
                        Image(systemName: "sparkles")
                        Text("BabySense Auto-Detect")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)

                    Spacer()

                    // Helper text
                    Text("Point at diaper, bottle, or health document")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.bottom, 20)

                    // Capture button
                    Button(action: capturePhoto) {
                        ZStack {
                            Circle()
                                .stroke(Color.white, lineWidth: 4)
                                .frame(width: 70, height: 70)

                            Circle()
                                .fill(Color.white)
                                .frame(width: 58, height: 58)
                        }
                    }
                    .disabled(isAnalyzing)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Capture")
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if isAnalyzing {
                    AnalyzingOverlay()
                }
            }
        }
    }

    private func capturePhoto() {
        // In production: Capture from camera
        // Here: Simulate with placeholder
        isAnalyzing = true

        Task {
            do {
                // Simulated analysis
                try await Task.sleep(nanoseconds: 2_000_000_000)
                analysisResult = "Analysis complete"
                isAnalyzing = false
            } catch {
                isAnalyzing = false
            }
        }
    }
}

struct AnalyzingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)

                Text("BabySense is analyzing...")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    CaptureView()
}
