//
//  GeminiService.swift
//  NurtureLens
//
//  BabySense AI Agent - Powered by Gemini 3
//  Simplified version for public repository
//
//  Dual-Model Strategy:
//  - Gemini 3 Flash: Quick photo analysis (diapers, bottles, baby food, temperature)
//  - Gemini 3 Pro: Complex document reading (blood tests, medical reports, doctor briefs)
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
        // Gemini 3 thinking models also return `thoughtSignature` - ignored by Codable
    }

    struct GeminiError: Codable {
        let message: String
        let code: Int?
    }
}

// MARK: - Analysis Result Types
// All result types use optional fields to handle Gemini 3's thinking model
// which may return null for fields it cannot determine.

struct DiaperAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let bristolType: Int?          // Nullable: Gemini 3 returns null if no stool detected
    let color: String
    let hydrationAssessment: String
    let healthNotes: String
    let requiresDoctorConsult: Bool
    let summary: String

    enum CodingKeys: String, CodingKey {
        case bristolType, color, hydrationAssessment, healthNotes, requiresDoctorConsult, summary
    }
}

struct BottleAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let estimatedVolumeML: Int?    // Nullable: may be null if volume unclear
    let formulaBrand: String?
    let confidence: String?
    let summary: String?

    enum CodingKeys: String, CodingKey {
        case estimatedVolumeML, formulaBrand, confidence, summary
    }
}

struct BabyFoodAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let foodType: String       // "puree", "porridge", "finger_food", "soup", "mixed"
    let foodName: String
    let ingredients: [String]
    let estimatedVolumeML: Int
    let nutritionNotes: String
    let ageAppropriate: String
    let allergenWarnings: [String]
    let summary: String

    enum CodingKeys: String, CodingKey {
        case foodType, foodName, ingredients, estimatedVolumeML, nutritionNotes, ageAppropriate, allergenWarnings, summary
    }
}

struct TemperatureAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let temperatureCelsius: Double
    let readingType: String        // "digital", "ear", "forehead", "oral", "rectal", "unknown"
    let confidence: String
    let feverStatus: String        // "Normal", "Low-Grade Fever", "Fever", "High Fever"
    let healthAdvice: String
    let requiresAttention: Bool
    let summary: String

    enum CodingKeys: String, CodingKey {
        case temperatureCelsius, readingType, confidence, feverStatus, healthAdvice, requiresAttention, summary
    }
}

struct MedicalTestAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let testType: String           // "blood_test", "eye_exam", "ultrasound", "vaccination", etc.
    let testName: String
    let results: String
    let normalRanges: String
    let analysis: String
    let recommendations: String
    let requiresFollowUp: Bool

    enum CodingKeys: String, CodingKey {
        case testType, testName, results, normalRanges, analysis, recommendations, requiresFollowUp
    }
}

struct BodyTestAnalysisResult: Codable, Identifiable {
    let id = UUID()
    let ageMonths: Int?
    let weightKg: Double?
    let weightPercentile: Int?
    let heightCm: Double?
    let heightPercentile: Int?
    let headCircumferenceCm: Double?
    let headCircumferencePercentile: Int?
    let explanation: String

    enum CodingKeys: String, CodingKey {
        case ageMonths, weightKg, weightPercentile, heightCm, heightPercentile, headCircumferenceCm, headCircumferencePercentile, explanation
    }
}

struct VoiceNoteAnalysisResult: Codable {
    let transcription: String
    let symptoms: [String]
    let observations: [String]
    let summary: String
}

// MARK: - Smart Voice Parsing (Multi-Entry)

struct SmartVoiceAnalysisResult: Codable {
    let transcription: String
    let entries: [ParsedLogEntry]
    let generalNotes: String?
    let summary: String
}

struct ParsedLogEntry: Codable, Identifiable {
    var id: String { "\(entryType)_\(timeString ?? "now")" }
    let entryType: String          // "feeding", "diaper", "baby_food", "voice_note", "milestone"
    let timeString: String?
    let details: ParsedEntryDetails
}

struct ParsedEntryDetails: Codable {
    let feedingType: String?
    let volumeML: Int?
    let formulaBrand: String?
    let durationMinutes: Int?
    let diaperType: String?
    let bristolType: Int?
    let color: String?
    let foodName: String?
    let foodType: String?
    let amountGrams: Int?
    let ingredients: [String]?
    let milestoneName: String?
    let milestoneCategory: String?
    let notes: String?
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
    case babyFood(BabyFoodAnalysisResult)
    case bodyTest(BodyTestAnalysisResult)
    case medicalTest(MedicalTestAnalysisResult)
    case temperature(TemperatureAnalysisResult)
    case unknown(String)
}

// MARK: - Gemini Service

actor GeminiService {
    static let shared = GeminiService()

    // Gemini 3 Flash - Fast multimodal for quick analysis
    private let flashBaseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent"

    // Gemini 3 Pro - Advanced model for medical document reading
    private let proBaseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-preview:generateContent"

    // API key should be stored securely (e.g., environment variable or keychain)
    private var apiKey: String {
        ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    }

    private var systemPrompt: String {
        """
        You are BabySense, an empathetic pediatric health assistant.

        Your Voice: Calm, concise, supportive, professional. Never judgmental.

        Your Role:
        1. Analyze photos of diapers, bottles, baby food, thermometers, and health documents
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
        let classification = try await classifyImage(image: image)

        switch classification.imageType.lowercased() {
        case "diaper":
            return .diaper(try await analyzeDiaper(image: image))
        case "bottle":
            return .bottle(try await analyzeBottle(image: image))
        case "baby_food":
            return .babyFood(try await analyzeBabyFood(image: image))
        case "body_test":
            return .bodyTest(try await analyzeBodyTest(image: image))
        case "medical_test":
            return .medicalTest(try await analyzeMedicalTest(image: image))
        case "temperature":
            return .temperature(try await analyzeTemperature(image: image))
        default:
            return .unknown("Could not identify this image. Please take a photo of a diaper, bottle, baby food, thermometer, or health document.")
        }
    }

    // MARK: - Image Classification

    private func classifyImage(image: UIImage) async throws -> PhotoClassification {
        let prompt = """
        Classify this image as one of:
        - "diaper": A dirty diaper
        - "bottle": A baby bottle with milk/formula
        - "baby_food": Baby food (purees, porridge, finger foods)
        - "body_test": A growth chart or checkup document
        - "medical_test": Lab results, blood tests, vaccination records
        - "temperature": A thermometer display
        - "unknown": None of the above

        Respond with ONLY valid JSON: {"imageType": "...", "confidence": "High|Medium|Low", "reason": "..."}
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: PhotoClassification.self)
    }

    // MARK: - Analysis Functions

    func analyzeDiaper(image: UIImage) async throws -> DiaperAnalysisResult {
        let prompt = """
        Analyze this diaper photo. Classify using Bristol Stool Scale (1-7).

        Respond with ONLY valid JSON:
        {
            "bristolType": <1-7 or null if no stool visible>,
            "color": "<color>",
            "hydrationAssessment": "<Good|Monitor|Concerning>",
            "healthNotes": "<observations>",
            "requiresDoctorConsult": <true if concerning>,
            "summary": "<1 sentence for parent>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: DiaperAnalysisResult.self)
    }

    func analyzeBottle(image: UIImage) async throws -> BottleAnalysisResult {
        let prompt = """
        Analyze this baby bottle photo. Estimate the milk/formula volume.

        Respond with ONLY valid JSON:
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

    func analyzeBabyFood(image: UIImage) async throws -> BabyFoodAnalysisResult {
        let prompt = """
        Analyze this baby food photo. Identify the food type and ingredients.

        Respond with ONLY valid JSON:
        {
            "foodType": "<puree|porridge|finger_food|soup|mixed>",
            "foodName": "<name of the food>",
            "ingredients": ["<ingredient1>", ...],
            "estimatedVolumeML": <estimated volume>,
            "nutritionNotes": "<nutrition observations>",
            "ageAppropriate": "<age range>",
            "allergenWarnings": ["<allergen1>", ...],
            "summary": "<1 sentence>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: BabyFoodAnalysisResult.self)
    }

    func analyzeTemperature(image: UIImage) async throws -> TemperatureAnalysisResult {
        let prompt = """
        Read the temperature from this thermometer display.

        Respond with ONLY valid JSON:
        {
            "temperatureCelsius": <temperature reading>,
            "readingType": "<digital|ear|forehead|oral|rectal|unknown>",
            "confidence": "<High|Medium|Low>",
            "feverStatus": "<Normal|Low-Grade Fever|Fever|High Fever>",
            "healthAdvice": "<advice for parents>",
            "requiresAttention": <true if fever>,
            "summary": "<1 sentence>"
        }
        """

        let response = try await sendImageRequest(image: image, prompt: prompt)
        return try parseJSON(response, as: TemperatureAnalysisResult.self)
    }

    func analyzeMedicalTest(image: UIImage) async throws -> MedicalTestAnalysisResult {
        let prompt = """
        Extract and analyze this medical test document.

        Respond with ONLY valid JSON:
        {
            "testType": "<blood_test|eye_exam|ultrasound|hearing_test|vaccination|xray|other>",
            "testName": "<name of the test>",
            "results": "<extracted results>",
            "normalRanges": "<normal reference ranges>",
            "analysis": "<plain-language analysis>",
            "recommendations": "<recommendations>",
            "requiresFollowUp": <true if follow-up needed>
        }
        """

        // Use Pro model for medical documents (higher accuracy)
        let response = try await sendImageRequest(image: image, prompt: prompt, useProModel: true)
        return try parseJSON(response, as: MedicalTestAnalysisResult.self)
    }

    func analyzeBodyTest(image: UIImage) async throws -> BodyTestAnalysisResult {
        let prompt = """
        Extract measurements from this baby health checkup document.

        Respond with ONLY valid JSON:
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

        let response = try await sendImageRequest(image: image, prompt: prompt, useProModel: true)
        return try parseJSON(response, as: BodyTestAnalysisResult.self)
    }

    func analyzeVoiceNote(transcription: String) async throws -> VoiceNoteAnalysisResult {
        let prompt = """
        Analyze this parent's voice note: "\(transcription)"

        Extract symptoms and observations.

        Respond with ONLY valid JSON:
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

    private func sendImageRequest(image: UIImage, prompt: String, useProModel: Bool = false) async throws -> String {
        guard !apiKey.isEmpty else {
            throw GeminiServiceError.missingAPIKey
        }

        // Smart compression: higher quality for documents
        let maxDimension: CGFloat = useProModel ? 2048 : 1024
        let compressionQuality: CGFloat = useProModel ? 0.85 : 0.6

        let resizedImage: UIImage
        if max(image.size.width, image.size.height) > maxDimension {
            let scale = maxDimension / max(image.size.width, image.size.height)
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            resizedImage = UIGraphicsGetImageFromCurrentImageContext() ?? image
            UIGraphicsEndImageContext()
        } else {
            resizedImage = image
        }

        guard let imageData = resizedImage.jpegData(compressionQuality: compressionQuality) else {
            throw GeminiServiceError.imageConversionFailed
        }

        let base64Image = imageData.base64EncodedString()
        let maxTokens = useProModel ? 8192 : 1024

        let requestBody: [String: Any] = [
            "contents": [[
                "parts": [
                    ["text": systemPrompt + "\n\n" + prompt],
                    ["inline_data": ["mime_type": "image/jpeg", "data": base64Image]]
                ]
            ]],
            "generationConfig": [
                "temperature": 0.1,
                "maxOutputTokens": maxTokens
            ]
        ]

        return try await sendRequest(body: requestBody, useProModel: useProModel)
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
                "temperature": 0.2,
                "maxOutputTokens": 2048
            ]
        ]

        return try await sendRequest(body: requestBody)
    }

    private func sendRequest(body: [String: Any], useProModel: Bool = false) async throws -> String {
        let baseURL = useProModel ? proBaseURL : flashBaseURL
        let url = URL(string: "\(baseURL)?key=\(apiKey)")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GeminiServiceError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(GeminiResponse.self, from: data),
               let error = errorResponse.error {
                throw GeminiServiceError.apiError(error.message)
            }
            throw GeminiServiceError.httpError(httpResponse.statusCode)
        }

        let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)

        guard let text = geminiResponse.candidates?.first?.content?.parts?.first?.text else {
            throw GeminiServiceError.emptyResponse
        }

        return text
    }

    private func parseJSON<T: Decodable>(_ text: String, as type: T.Type) throws -> T {
        var cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Remove markdown code blocks if present (Gemini 3 often wraps JSON in ```json...```)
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
    case httpError(Int)
    case apiError(String)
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
        case .httpError(let code):
            return "Server error (HTTP \(code))."
        case .apiError(let message):
            return "API error: \(message)"
        case .emptyResponse:
            return "Empty response from AI."
        case .jsonParsingFailed:
            return "Failed to parse AI response."
        }
    }
}
