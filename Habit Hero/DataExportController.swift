//
//  DataExportController.swift
//  Habit Hero App
//
//  Created by Alex Walters on 25/08/2025.
//


// DataExportController.swift
// Habit Hero App

import Foundation
import Combine

/// Holds the generated file URL and exposes a simple export() API.
/// Using @Published URL lets us present a sheet with `.sheet(item:)`.
final class DataExportController: ObservableObject {
    @Published var exportedURL: URL?

    /// Build CSV and publish a file URL (triggers the share sheet via `.sheet(item:)`).
    func exportCSV(profile: UserProfile?, things: [Thing], days: [Day]) {
        let csv = CSVExporter.buildCombinedCSV(profile: profile, things: things, days: days)

        do {
            let df = DateFormatter()
            df.dateFormat = "yyyy-MM-dd"
            let filename = "HabitHeroExport-\(df.string(from: Date())).csv"
            let url = try CSVExporter.writeTempFile(filename: filename, contents: csv)
            exportedURL = url
        } catch {
            print("Failed to export CSV:", error)
            exportedURL = nil
        }
    }
}
