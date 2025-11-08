//
//  Day.swift
//  Habit Hero App
//

import Foundation
import SwiftData

@Model
final class Day {
    var id: UUID
    var date: Date
    var mood: Mood?              // optional for legacy safety
    var notes: String
    var things: [Thing]
    var totalPoints: Int

    init(date: Date = .now) {
        self.id = UUID()
        self.date = date
        self.mood = .neutral     // safe default
        self.notes = ""
        self.things = []
        self.totalPoints = 0
    }

    enum Mood: String, Codable, CaseIterable {
        case terrible, bad, neutral, good, excellent

        var emoji: String {
            switch self {
            case .terrible: return "😫"
            case .bad:      return "😕"
            case .neutral:  return "😶"
            case .good:     return "😄"
            case .excellent:return "🥳"
            }
        }

        var points: Int {
            switch self {
            case .terrible: return -2
            case .bad:      return -1
            case .neutral:  return 0
            case .good:     return 1
            case .excellent:return 2
            }
        }

        // Capitalized label for UI
        var displayName: String {
            rawValue.prefix(1).capitalized + rawValue.dropFirst()
        }

        // Case-insensitive decode so legacy values like "Neutral" won't crash
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let raw = (try? container.decode(String.self))?.lowercased() ?? "neutral"
            self = Mood(rawValue: raw) ?? .neutral
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.rawValue)
        }
    }

    // Query predicate for "today"
    static func currentDayPredicate() -> Predicate<Day> {
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: .now)
        let end = cal.date(byAdding: .day, value: 1, to: start) ?? .now
        return #Predicate { $0.date >= start && $0.date < end }
    }

    // Convenience
    var moodPoints: Int { (mood?.points) ?? 0 }
}
