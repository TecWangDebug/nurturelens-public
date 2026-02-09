//
//  MilestoneLog.swift
//  NurtureLens
//

import Foundation
import SwiftData

@Model
final class MilestoneLog {
    var id: UUID
    var timestamp: Date
    var milestoneName: String
    var categoryRaw: String      // "physical", "cognitive", "social", "language", "feeding", "sleep", "other"
    var notes: String
    var aiSummary: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        milestoneName: String,
        category: String = "other",
        notes: String = "",
        aiSummary: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.milestoneName = milestoneName
        self.categoryRaw = category
        self.notes = notes
        self.aiSummary = aiSummary
    }
}
