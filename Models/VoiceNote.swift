//
//  VoiceNote.swift
//  NurtureLens
//

import Foundation
import SwiftData

@Model
final class VoiceNote {
    var id: UUID
    var timestamp: Date
    var transcription: String
    var symptoms: [String]
    var observations: [String]
    var aiSummary: String
    var audioPath: String?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        transcription: String = "",
        symptoms: [String] = [],
        observations: [String] = [],
        aiSummary: String = "",
        audioPath: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.transcription = transcription
        self.symptoms = symptoms
        self.observations = observations
        self.aiSummary = aiSummary
        self.audioPath = audioPath
    }
}
