//
//  AnalyticsView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import SwiftUI
import SwiftData

struct AnalyticsView: View {
    
    @Environment(\.modelContext) private var context
    @Query private var days: [Day]
    @Query private var things: [Thing]
    @Query private var userProfiles: [UserProfile]
    
    @State private var selectedTimeframe: Timeframe = .week
    
    private var userProfile: UserProfile {
        if let profile = userProfiles.first {
            return profile
        } else {
            let newProfile = UserProfile()
            context.insert(newProfile)
            try? context.save()
            return newProfile
        }
    }
    
    // Days filtered to the currently selected timeframe
    private var filteredDays: [Day] {
        let calendar = Calendar.autoupdatingCurrent
        let startDate: Date
        switch selectedTimeframe {
        case .week:
            startDate = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        case .month:
            startDate = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        case .year:
            startDate = calendar.dateInterval(of: .year, for: Date())?.start ?? Date()
        }
        return days
            .filter { $0.date >= startDate }
            .sorted { $0.date < $1.date }
    }
    
    private var categories: [String] {
        let allCategories = things.map { $0.category }
        return Array(Set(allCategories)).sorted()
    }
    
    // MARK: - Totals (respect the selected timeframe)
    // Total habits logged = total completion events within the range
    private var totalHabitsLoggedInRange: Int {
        filteredDays.reduce(0) { $0 + $1.things.count }
    }
    // Total habits completed = number of unique habits completed at least once in the range
    private var totalHabitsCompletedUniqueInRange: Int {
        let completedIDs = Set(filteredDays.flatMap { day in
            day.things.map { $0.id }
        })
        return completedIDs.count
    }
    // Moods tracked = days in the range with a non-neutral mood
    private var moodsTrackedInRange: Int {
        filteredDays.filter { $0.mood != nil && $0.mood != .neutral }.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerSection
                headerStats
                timeframeSelector
                totalsBox
                categoryBreakdown
                topHabits
                streakInfo
                moodTracking
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
    
    // MARK: Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Progress")
                    .font(.largeTitle)
                    .bold()
                Text("See how your habits add up over time.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
        }
    }
    
    // MARK: Header Stats (kept as all‑time for now)
    private var headerStats: some View {
        VStack(spacing: 16) {
            HStack {
                StatCard(
                    title: "Total Points",
                    value: "\(userProfile.totalPoints)",
                    icon: "star.fill",
                    color: .orange
                )
                StatCard(
                    title: "Current Level",
                    value: "\(userProfile.level)",
                    icon: "trophy.fill",
                    color: .yellow
                )
            }
            HStack {
                StatCard(
                    title: "Current Streak",
                    value: "\(userProfile.streakDays) days",
                    icon: "flame.fill",
                    color: .red
                )
                StatCard(
                    title: "Habits Completed",
                    value: "\(userProfile.totalHabitsCompleted)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
            }
        }
    }
    
    // MARK: Timeframe Picker
    private var timeframeSelector: some View {
        Picker("Timeframe", selection: $selectedTimeframe) {
            ForEach(Timeframe.allCases, id: \.self) { timeframe in
                Text(timeframe.rawValue).tag(timeframe)
            }
        }
        .pickerStyle(.segmented)
    }
    
    // MARK: Totals Box (now reflects selected timeframe)
    private var totalsBox: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Totals")
                .font(.headline)
                .bold()
            
            VStack(spacing: 10) {
                TotalsRow(
                    title: "Total habits logged",
                    value: "\(totalHabitsLoggedInRange)",
                    icon: "list.bullet.rectangle.fill",
                    color: .blue
                )
                TotalsRow(
                    title: "Total habits completed",
                    value: "\(totalHabitsCompletedUniqueInRange)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                TotalsRow(
                    title: "Moods tracked",
                    value: "\(moodsTrackedInRange)",
                    icon: "face.smiling.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .whiteCard(cornerRadius: 20)
    }
    
    // MARK: Category Breakdown (unique habits completed in timeframe per category)
    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Category Breakdown")
                .font(.headline)
                .bold()
            
            let completedIDs = Set(filteredDays.flatMap { $0.things.map { $0.id } })
            
            ForEach(categories, id: \.self) { category in
                let categoryThings = things.filter { $0.category == category }
                let completedCount = categoryThings.filter { completedIDs.contains($0.id) }.count
                
                HStack {
                    Text(category)
                        .font(.subheadline)
                    Spacer()
                    Text("\(completedCount)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .whiteCard(cornerRadius: 20)
    }
    
    // MARK: Top Habits (still all‑time)
    private var topHabits: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Performing Habits")
                .font(.headline)
                .bold()
            
            let sortedThings = things.sorted { $0.totalCompletions > $1.totalCompletions }
            
            ForEach(Array(sortedThings.prefix(5)), id: \.id) { thing in
                HStack {
                    Text(thing.title)
                        .font(.subheadline)
                    Spacer()
                    Text("\(thing.totalCompletions) times")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("\(thing.streakCount) day streak")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .whiteCard(cornerRadius: 20)
    }
    
    // MARK: Streak Info (all‑time)
    private var streakInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Streak Information")
                .font(.headline)
                .bold()
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Current Streak")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(userProfile.streakDays) days")
                        .font(.title2)
                        .bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Longest Streak")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(userProfile.longestStreak) days")
                        .font(.title2)
                        .bold()
                }
            }
        }
        .padding()
        .whiteCard(cornerRadius: 20)
    }
    
    // MARK: Mood Tracking (placeholder)
    private var moodTracking: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Tracking")
                .font(.headline)
                .bold()
            
            Text("Mood stats are coming soon! Stay tuned.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .whiteCard(cornerRadius: 20)
    }
    
    enum Timeframe: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
}

struct TotalsRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.title3)
                    .bold()
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .bold()
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .whiteCard(cornerRadius: 20)
    }
}

#Preview {
    AnalyticsView()
}
