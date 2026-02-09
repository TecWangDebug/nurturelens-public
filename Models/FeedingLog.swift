//
//  FeedingLog.swift
//  NurtureLens
//

import Foundation
import SwiftData

enum FeedingType: String, Codable, CaseIterable {
    case bottle = "Bottle"
    case breast = "Breast"
    case solid = "Solid Food"
}

@Model
final class FeedingLog {
    var id: UUID
    var timestamp: Date
    var feedingTypeRaw: String
    var volumeML: Int?
    var durationMinutes: Int?
    var formulaBrand: String?
    var notes: String
    var aiEstimatedVolume: Int?
    var aiSummary: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        feedingType: FeedingType = .bottle,
        volumeML: Int? = nil,
        durationMinutes: Int? = nil,
        formulaBrand: String? = nil,
        notes: String = "",
        aiEstimatedVolume: Int? = nil,
        aiSummary: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.feedingTypeRaw = feedingType.rawValue
        self.volumeML = volumeML
        self.durationMinutes = durationMinutes
        self.formulaBrand = formulaBrand
        self.notes = notes
        self.aiEstimatedVolume = aiEstimatedVolume
        self.aiSummary = aiSummary
    }

    var feedingType: FeedingType {
        FeedingType(rawValue: feedingTypeRaw) ?? .bottle
    }

    var displayAmount: String {
        if let volume = volumeML {
            return "\(volume)ml"
        } else if let duration = durationMinutes {
            return "\(duration) min"
        }
        return ""
    }
}
