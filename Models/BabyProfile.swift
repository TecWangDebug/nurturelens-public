//
//  BabyProfile.swift
//  NurtureLens
//

import Foundation
import SwiftData

enum BabyGender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    case notSpecified = "not_specified"

    var displayName: String {
        switch self {
        case .male: return "Boy"
        case .female: return "Girl"
        case .notSpecified: return "Not Specified"
        }
    }
}

@Model
final class BabyProfile {
    var id: UUID
    var name: String
    var birthDate: Date
    var genderRaw: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String = "",
        birthDate: Date = Date(),
        gender: BabyGender = .notSpecified,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.genderRaw = gender.rawValue
        self.createdAt = createdAt
    }

    var gender: BabyGender {
        get { BabyGender(rawValue: genderRaw) ?? .notSpecified }
        set { genderRaw = newValue.rawValue }
    }

    var ageInMonths: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month], from: birthDate, to: Date())
        return max(0, components.month ?? 0)
    }

    var ageDescription: String {
        let months = ageInMonths
        if months < 1 {
            return "Newborn"
        } else if months < 24 {
            return "\(months) months old"
        } else {
            let years = months / 12
            return "\(years) years old"
        }
    }
}
