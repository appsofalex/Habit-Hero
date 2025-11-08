//
//  CSVExporter.swift
//  Habit Hero App
//
//  Created by Alex Walters on 25/08/2025.
//

import Foundation

enum CSVExporter {
    private static func escape(_ raw: String) -> String {
        let needsQuoting = raw.contains(",") || raw.contains("\"") || raw.contains("\n") || raw.contains("\r")
        if needsQuoting {
            let doubled = raw.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(doubled)\""
        } else {
            return raw
        }
    }

    private static func line(_ fields: [String]) -> String {
        fields.map { escape($0) }.joined(separator: ",")
    }

    static func buildCombinedCSV(
        profile: UserProfile?,
        things: [Thing],
        days: [Day]
    ) -> String {
        var rows: [String] = []

        rows.append(line([
            "record_type","id","title","description","category","difficulty","is_premium",
            "total_completions","streak_count","date","mood","total_points","notes",
            "username","level","total_points_profile"
        ]))

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime]

        for t in things {
            rows.append(line([
                "thing", String(describing: t.id), t.title, t.thingDescription, t.category,
                t.difficulty.rawValue, t.isPremium ? "true" : "false",
                String(t.totalCompletions), String(t.streakCount),
                "","","","","","",""
            ]))
        }

        for d in days {
            rows.append(line([
                "day", String(describing: d.id),"","","","","","","",
                iso.string(from: d.date), d.mood!.rawValue, String(d.totalPoints), d.notes,
                "","",""
            ]))
        }

        if let p = profile {
            rows.append(line([
                "profile", String(describing: p.id),"","","","","","","",
                "","","","", p.username.isEmpty ? "User" : p.username,
                String(p.level), String(p.totalPoints)
            ]))
        }

        return rows.joined(separator: "\n")
    }

    static func writeTempFile(filename: String, contents: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try contents.data(using: .utf8)?.write(to: url, options: .atomic)
        return url
    }
}
