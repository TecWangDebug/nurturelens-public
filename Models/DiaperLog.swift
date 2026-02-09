//
//  DiaperLog.swift
//  NurtureLens
//

import Foundation
import SwiftData

enum BristolStoolType: Int, Codable, CaseIterable {
    case type1 = 1  // Separate hard lumps
    case type2 = 2  // Lumpy sausage
    case type3 = 3  // Cracked sausage
    case type4 = 4  // Smooth snake (ideal)
    case type5 = 5  // Soft blobs
    case type6 = 6  // Mushy
    case type7 = 7  // Liquid
}

enum StoolColor: String, Codable, CaseIterable {
    case mustardYellow = "Mustard Yellow"
    case yellow = "Yellow"
    case brown = "Brown"
    case green = "Green"
    case darkGreen = "Dark Green"
    case orange = "Orange"
    case black = "Black"
    case white = "White"
    case red = "Red"
    case clayPale = "Clay/Pale"

    var requiresDoctorConsult: Bool {
        switch self {
        case .white, .red, .black, .clayPale:
            return true
        default:
            return false
        }
    }
}

@Model
final class DiaperLog {
    var id: UUID
    var timestamp: Date
    var bristolType: Int
    var colorRaw: String
    var hydrationAssessment: String
    var healthNotes: String
    var requiresDoctorConsult: Bool
    var aiSummary: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        bristolType: BristolStoolType,
        color: StoolColor,
        hydrationAssessment: String = "",
        healthNotes: String = "",
        aiSummary: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.bristolType = bristolType.rawValue
        self.colorRaw = color.rawValue
        self.hydrationAssessment = hydrationAssessment
        self.healthNotes = healthNotes
        self.requiresDoctorConsult = color.requiresDoctorConsult
        self.aiSummary = aiSummary
    }

    var stoolType: BristolStoolType {
        BristolStoolType(rawValue: bristolType) ?? .type4
    }

    var color: StoolColor {
        StoolColor(rawValue: colorRaw) ?? .brown
    }
}
