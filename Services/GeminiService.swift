//
//  GeminiService.swift
//  NurtureLens
//
//  BabySense AI Agent - Powered by Gemini 3
//  Simplified version for public repository
//

import Foundation
import UIKit

// MARK: - Gemini API Response Types

struct GeminiResponse: Codable {
    let candidates: [Candidate]?
    let error: GeminiError?

    struct Candidate: Codable {
        let content: Content?
    }

    struct Content: Codable {
        let parts: [Part]?
    }

    struct Part: Codable {
        let text: String?
    }

    struct GeminiError: Codable {
        let message: String
        let code: Int?
    }
}

// MARK: - Analysis Result Types

struct DiaperAnalysisResult: Codable {
    let bristolType: Int
    let color: String
    let hydrationAssessment: String
    let healthNotes: String
    let requiresDoctorConsult: Bool
    let summary: String
}

struct BottleAnalysisResult: Codable {
    let estimatedVolumeML: Int
    let formulaBrand: String?
    let confidence: String
    let summary: String
}

struct VoiceNoteAnalysisResult: Codable {
    let transcription: String
    let symptoms: [String]
    let observations: [String]
    let summary: String
}

struct BodyTestAnalysisResult: Codable {
    let ageMonths: Int?
    let weightKg: Double?
    let weightPercentile: Int?
    let heightCm: Double?
    let heightPercentile: Int?
    let headCircumferenceCm: Double?
    let headCircumferencePercentile: Int?
    let explanation: String
}

// MARK: - Photo Classification

struct PhotoClassification: Codable {
    let imageType: String
    let confidence: String
    let reason: String
}

enum PhotoAnalysisResult {
    case diaper(DiaperAnalysisResult)
    case bottle(BottleAnalysisResult)
    case bodyTest(BodyTestAnalysisResult)
    case unknown(String)
}

// MARK: - Gemini Service

actor GeminiService {
    static let shared = GeminiService()

    // Gemini 3 Flash for quick analysis
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent"

    // API key should be stored securely (e.g., environment variable or keychain)
    private var apiKey: String {
        // In production, load from secure storage
        ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    }

    private var systemPrompt: String {
        """
        You are BabySense, an empathetic pediatric health assistant.

        Your Voice: Calm, concise, supportive, professional. Never judgmental.

        Your Role:
        1. Analyze photos of diapers, bottles, and health documents
        2. Extract structured data for parent logging
        3. Flag concerning symptoms with "Consult Doctor" warnings
        4. Provide age-appropriate context when baby's age is known

        Always respond with valid JSON in the exact format requested.
        """
    }

    private init() {}

    // MARK: - Public API

    /// Auto-detect photo type and analyze accordingly
    func analyzePhoto(image: UIImage) async throws -> PhotoAnalysisResult {
        // First, classify the image
        let classification = try await classifyImage(image: image)

        // Route to appropriate analyzer
        switch classification.imageType.lowercased() {
        case "diaper":
            let result = try await analyzeDiaper(image: image)
            return .diaper(result)
        case "bottle":
            let result = try await analyzeBottle(image: image)
            return .bottle(result)
        case "body_test":
            let result = try await analyzeBodyTest(image: image)
            return .bodyTest(result)
        default:
            return .unknown("Could not identify this image type.")
        }
    }

    // MARK: - Image Classification

    private func classifyImage(image: UIImage) async throws -> PhotoClassification {
        let prompt = """
        Classify this image as one of:
        - "diaper": A dirty diaper
        - "bottle": A baby bottle with milk/formula
        - "body_test": A health checkup document
        - "unknown": None of the above

        Respond with JSON: {"imageType": "...", "confidence": "High|Medium|Low", "reason": "..."}
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: PhotoClassification.self)
    }

    // MARK: - Diaper Analysis

    func analyzeDiaper(image: UIImage) async throws -> DiaperAnalysisResult {
        let prompt = """
        Analyze this diaper photo. Classify using Bristol Stool Scale (1-7).

        Respond with JSON:
        {
            "bristolType": <1-7>,
            "color": "<color>",
            "hydrationAssessment": "<Good|Monitor|Concerning>",
            "healthNotes": "<observations>",
            "requiresDoctorConsult": <true if concerning color>,
            "summary": "<1 sentence for parent>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: DiaperAnalysisResult.self)
    }

    // MARK: - Bottle Analysis

    func analyzeBottle(image: UIImage) async throws -> BottleAnalysisResult {
        let prompt = """
        Analyze this baby bottle photo. Estimate the milk/formula volume.

        Respond with JSON:
        {
            "estimatedVolumeML": <volume in ml>,
            "formulaBrand": "<brand if visible, or null>",
            "confidence": "<High|Medium|Low>",
            "summary": "<1 sentence>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: BottleAnalysisResult.self)
    }

    // MARK: - Body Test Analysis

    func analyzeBodyTest(image: UIImage) async throws -> BodyTestAnalysisResult {
        let prompt = """
        Extract measurements from this baby health checkup document.

        Respond with JSON:
        {
            "ageMonths": <age or null>,
            "weightKg": <weight or null>,
            "weightPercentile": <percentile or null>,
            "heightCm": <height or null>,
            "heightPercentile": <percentile or null>,
            "headCircumferenceCm": <head circ or null>,
            "headCircumferencePercentile": <percentile or null>,
            "explanation": "<plain-language explanation>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: BodyTestAnalysisResult.self)
    }

    // MARK: - Voice Note Analysis

    func analyzeVoiceNote(transcription: String) async throws -> VoiceNoteAnalysisResult {
        let prompt = """
        Analyze this parent's voice note: "\(transcription)"

        Extract symptoms and observations.

        Respond with JSON:
        {
            "transcription": "<cleaned transcription>",
            "symptoms": ["<symptom1>", ...],
            "observations": ["<observation1>", ...],
            "summary": "<1 sentence summary>"
        }
        """

        let response = try await sendTextRequest(prompt: prompt)
        return try parseJSON(response, as: VoiceNoteAnalysisResult.self)
    }

    // MARK: - Private Helpers

    private func sendImageRequest(image: UIImage, prompt: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw GeminiServiceError.missingAPIKey
        }

        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw GeminiServiceError.imageConversionFailed
        }

        let base64Image = imageData.base64EncodedString()

        let requestBody: [String: Any] = [
            "contents": [[
                "parts": [
                    ["text": systemPrompt + "\n\n" + prompt],
                    ["inline_data": ["mime_type": "image/jpeg", "data": base64Image]]
                ]
            ]],
            "generationConfig": [
                "temperature": 0.1,
                "maxOutputTokens": 1024
            ]
        ]

        return try await sendRequest(body: requestBody)
    }

    private func sendTextRequest(prompt: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw GeminiServiceError.missingAPIKey
        }

        let requestBody: [String: Any] = [
            "contents": [[
                "parts": [["text": systemPrompt + "\n\n" + prompt]]
            ]],
            "generationConfig": [
                "temperature": 0.1,
                "maxOutputTokens": 1024
            ]
        ]

        return try await sendRequest(body: requestBody)
    }

    private func sendRequest(body: [String: Any]) async throws -> String {
        let url = URL(string: "\(baseURL)?key=\(apiKey)")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GeminiServiceError.invalidResponse
        }

        let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)

        guard let text = geminiResponse.candidates?.first?.content?.parts?.first?.text else {
            throw GeminiServiceError.emptyResponse
        }

        return text
    }

    private func parseJSON<T: Decodable>(_ text: String, as type: T.Type) throws -> T {
        var cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Remove markdown code blocks if present
        if cleanedText.hasPrefix("```json") {
            cleanedText = String(cleanedText.dropFirst(7))
        } else if cleanedText.hasPrefix("```") {
            cleanedText = String(cleanedText.dropFirst(3))
        }
        if cleanedText.hasSuffix("```") {
            cleanedText = String(cleanedText.dropLast(3))
        }

        cleanedText = cleanedText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleanedText.data(using: .utf8) else {
            throw GeminiServiceError.jsonParsingFailed
        }

        return try JSONDecoder().decode(T.self, from: jsonData)
    }
}

// MARK: - Errors

enum GeminiServiceError: LocalizedError {
    case missingAPIKey
    case imageConversionFailed
    case invalidResponse
    case emptyResponse
    case jsonParsingFailed

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Gemini API key not configured."
        case .imageConversionFailed:
            return "Failed to process image."
        case .invalidResponse:
            return "Invalid response from server."
        case .emptyResponse:
            return "Empty response from AI."
        case .jsonParsingFailed:
            return "Failed to parse AI response."
        }
    }
}
