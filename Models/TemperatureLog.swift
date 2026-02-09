//
//  TemperatureLog.swift
//  NurtureLens
//

import Foundation
import SwiftData

@Model
final class TemperatureLog {
    var id: UUID
    var timestamp: Date
    var temperatureCelsius: Double
    var notes: String
    var aiSummary: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        temperatureCelsius: Double,
        notes: String = "",
        aiSummary: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.temperatureCelsius = temperatureCelsius
        self.notes = notes
        self.aiSummary = aiSummary
    }
}
