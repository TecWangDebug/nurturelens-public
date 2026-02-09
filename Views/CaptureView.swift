//
//  CaptureView.swift
//  NurtureLens
//
//  Main camera interface for BabySense AI analysis
//  Uses .sheet(item:) pattern to avoid SwiftUI race conditions with result presentation
//

import SwiftUI
import AVFoundation

struct CaptureView: View {
    @State private var capturedImage: UIImage?
    @State private var isAnalyzing = false
    @State private var analysisError: String?
    @State private var showError = false

    // Analysis results - using Identifiable optionals for .sheet(item:)
    @State private var diaperResult: DiaperAnalysisResult?
    @State private var bottleResult: BottleAnalysisResult?
    @State private var babyFoodResult: BabyFoodAnalysisResult?
    @State private var temperatureResult: TemperatureAnalysisResult?
    @State private var medicalTestResult: MedicalTestAnalysisResult?
    @State private var bodyTestResult: BodyTestAnalysisResult?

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
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)

                    Spacer()

                    // Helper text
                    Text("Point at diaper, bottle, thermometer, or health doc")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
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
            // Using .sheet(item:) ensures the result data is available when the sheet renders
            // This avoids the SwiftUI race condition where .sheet(isPresented:) + if-let
            // can open an empty sheet before the @State variable propagates.
            .sheet(item: $diaperResult) { result in
                ResultPlaceholderView(title: "Diaper Analysis", summary: result.summary)
            }
            .sheet(item: $bottleResult) { result in
                ResultPlaceholderView(title: "Bottle Analysis", summary: result.summary ?? "Analysis complete")
            }
            .sheet(item: $babyFoodResult) { result in
                ResultPlaceholderView(title: "Baby Food Analysis", summary: result.summary)
            }
            .sheet(item: $temperatureResult) { result in
                ResultPlaceholderView(title: "Temperature Reading", summary: result.summary)
            }
            .sheet(item: $medicalTestResult) { result in
                ResultPlaceholderView(title: "Medical Test", summary: result.analysis)
            }
            .sheet(item: $bodyTestResult) { result in
                ResultPlaceholderView(title: "Growth Check", summary: result.explanation)
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(analysisError ?? "An unknown error occurred")
            }
        }
    }

    private func capturePhoto() {
        // In production: Capture from AVCaptureSession
        // Here: Simulate with placeholder
        isAnalyzing = true

        Task {
            do {
                guard let image = capturedImage else {
                    // Simulated analysis delay
                    try await Task.sleep(nanoseconds: 2_000_000_000)
                    isAnalyzing = false
                    return
                }

                let result = try await GeminiService.shared.analyzePhoto(image: image)
                isAnalyzing = false

                switch result {
                case .diaper(let analysis):
                    diaperResult = analysis
                case .bottle(let analysis):
                    bottleResult = analysis
                case .babyFood(let analysis):
                    babyFoodResult = analysis
                case .temperature(let analysis):
                    temperatureResult = analysis
                case .medicalTest(let analysis):
                    medicalTestResult = analysis
                case .bodyTest(let analysis):
                    bodyTestResult = analysis
                case .unknown(let message):
                    analysisError = message
                    showError = true
                }
            } catch {
                isAnalyzing = false
                analysisError = error.localizedDescription
                showError = true
            }
        }
    }
}

// MARK: - Supporting Views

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
                    .foregroundStyle(.white)
            }
        }
    }
}

struct ResultPlaceholderView: View {
    let title: String
    let summary: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "sparkles")
                    .font(.largeTitle)
                    .foregroundStyle(.green)

                Text(summary)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CaptureView()
}
