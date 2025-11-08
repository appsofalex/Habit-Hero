// HabitHero.swift
// HabitHeroApp.swift
//

import SwiftUI
import SwiftData

@main
struct HabitHeroApp: App {
    private let modelContainer: ModelContainer
    
    init() {
        // Define your schema explicitly
        let schema = Schema([Day.self, Thing.self, UserProfile.self])
        
        // Fixed store URL so we can recover/delete if schema changes during development
        let storeURL: URL = {
            let base = try? FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            return (base ?? FileManager.default.temporaryDirectory)
                .appendingPathComponent("Model.store")
        }()
        
        let config = ModelConfiguration(schema: schema, url: storeURL)
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Likely a schema change without a migration (e.g., made Day.mood optional).
            // One-time recovery for development: remove the incompatible store and recreate it.
            try? FileManager.default.removeItem(at: storeURL)
            do {
                modelContainer = try ModelContainer(for: schema, configurations: [config])
            } catch {
                fatalError("Unrecoverable SwiftData error after store reset: \(error)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            AppThemedRootView()
                .modelContainer(modelContainer)
                .task { safeBackfillMissingMood() }   // no await
        }
    }
    
    private func backfillMissingMood() {
        Task.detached(priority: .background) {
            let context = ModelContext(modelContainer)
            context.autosaveEnabled = false
            let predicate = #Predicate<Day> { $0.mood == nil }
            let desc = FetchDescriptor<Day>(predicate: predicate)
            do {
                let rows = try context.fetch(desc)
                guard !rows.isEmpty else { return }
                for d in rows { d.mood = .neutral }
                try context.save()
            } catch {
                print("Backfill failed: \(error)")
            }
        }
    }

    // Safer backfill that avoids referencing the `mood` keypath in the SQL predicate.
    // Some legacy stores may not yet have the `mood` column; fetching with a predicate
    // on that keypath can crash inside Core Data/SQLite before Swift can catch it.
    private func safeBackfillMissingMood() {
        Task.detached(priority: .background) {
            let context = ModelContext(modelContainer)
            context.autosaveEnabled = false

            do {
                // Fetch without a predicate so SQL doesn’t reference `mood`.
                var desc = FetchDescriptor<Day>()
                // Optional safety if you have a very large dataset.
                // desc.fetchLimit = 10000
                let rows = try context.fetch(desc)

                var changed = false
                for d in rows where d.mood == nil {
                    d.mood = .neutral
                    changed = true
                }
                if changed {
                    try context.save()
                }
            } catch {
                print("Safe backfill skipped due to fetch/save error: \(error)")
            }
        }
    }
    
    /// Wraps the root view and applies System/Light/Dark from @AppStorage("appTheme")
    private struct AppThemedRootView: View {
        @AppStorage("appTheme") private var appTheme: String = "system"
        
        // Map persisted theme to SwiftUI's ColorScheme; nil means "follow system"
        private var colorScheme: ColorScheme? {
            switch appTheme {
            case "light": return .light
            case "dark":  return .dark
            default:      return nil
            }
        }
        
        var body: some View {
            HomeView()
                .preferredColorScheme(colorScheme)
        }
    }
}
