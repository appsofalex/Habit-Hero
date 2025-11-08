//
//  ThingsView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import SwiftUI
import SwiftData

struct ThingsView: View {
    
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    
    @Query(filter: Day.currentDayPredicate(),
           sort: \.date) private var today: [Day]
    
    @Query(filter: #Predicate<Thing> { $0.isHidden != true })
    private var things: [Thing]
    
    @Query private var userProfiles: [UserProfile]
    
    @State private var showAddView: Bool = false
    @State private var selectedCategory: String = "All"
    @State private var showPremiumUpgrade = false
    
    @State private var showUndoToast: Bool = false
    @State private var undoTimer: Timer?
    @State private var recentlyDeleted: DeletedThingBackup?
    
    // Tracks the start of the current calendar day; changes when the day rolls over
    @State private var startOfToday: Date = Calendar.autoupdatingCurrent.startOfDay(for: .now)

    private struct DeletedThingBackup {
        let title: String
        let category: String
        let difficulty: Thing.Difficulty
        let isPremium: Bool
        let streakCount: Int
        let totalCompletions: Int
        let lastUpdated: Date
        let wasCompletedToday: Bool
    }
    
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
    
    private var categories: [String] {
        let allCategories = things.map { $0.category }
        return ["All"] + Array(Set(allCategories)).sorted()
    }
    
    private var filteredThings: [Thing] {
        if selectedCategory == "All" {
            return things
        } else {
            return things.filter { $0.category == selectedCategory }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                headerSection
                
                // Category Filter
                categoryFilter
                
                // Habits List
                habitsList
                
                Spacer()
                
                // Add Button
                addButton
            }
            .padding()
            .sheet(isPresented: $showAddView) {
                AddThingView()
                    .presentationDetents([.fraction(0.6)])
            }
            .sheet(isPresented: $showPremiumUpgrade) {
                PremiumView()
            }
            
            // Undo Toast
            if showUndoToast {
                undoToast
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
        }
        // Changing this id forces a redraw when the day changes
        .id(startOfToday)
        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: showUndoToast)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        // Ensure we react when the calendar day changes while the app is running
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            handleDayBoundaryChangeIfNeeded()
        }
        // Also check when returning to foreground (in case the day changed while app was backgrounded)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                handleDayBoundaryChangeIfNeeded()
            }
        }
        .onAppear {
            // Make sure today's Day exists and the UI is in sync on first appearance
            handleDayBoundaryChangeIfNeeded()
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Habits")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("These are the things that make you feel positive and uplifted.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Stats
            HStack(spacing: 12) {
                StatBadge(title: "Total", value: "\(things.count)")
                // Use all-time completed total so it doesn't reset each day
                StatBadge(title: "Completed", value: "\(userProfile.totalHabitsCompleted)")
                StatBadge(title: "Streak", value: "\(userProfile.streakDays) days")
            }
        }
        .padding([.bottom], 6)
    }
    
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    Button(action: {
                        selectedCategory = category
                    }) {
                        Text(category)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedCategory == category ? Color.blue : Color(.systemGray6))
                            .foregroundColor(selectedCategory == category ? .white : .primary)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var habitsList: some View {
        List {
            if filteredThings.isEmpty {
                VStack { emptyState }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear) // <-- enables full corner radius
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(filteredThings) { thing in
                    HabitCard(
                        thing: thing,
                        isCompleted: getToday().things.contains(thing),
                        onToggle: { toggleHabit(thing) }
                    )
                    .whiteCard(cornerRadius: 20)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 2)
                    // Enable swipe-to-delete on each row
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteThing(thing)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
    }
    
    private var emptyState: some View {
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                Image(systemName: "list.bullet.circle")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)
                Text("No habits yet")
                    .font(.headline)
                    .bold()
                Text("Add your first habit to get started!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(.systemBackground))
            )
            .padding(18)
        }
        .whiteCard(cornerRadius: 24)
        .padding(.vertical, 6)
    }
    
    private var addButton: some View {
        Button(action: {
            // Check if user can add more habits (premium restriction)
            if !userProfile.canAccessPremiumFeatures && things.count >= 5 {
                showPremiumUpgrade = true
            } else {
                showAddView.toggle()
            }
        }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add New Habit")
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(12)
        }
        .disabled(!userProfile.canAccessPremiumFeatures && things.count >= 5)
    }
    
    private var undoToast: some View {
        HStack(spacing: 12) {
            Image(systemName: "trash")
            Text("Habit deleted")
                .font(.subheadline)
                .lineLimit(1)
            Spacer()
            Button("Undo") { undoDelete() }
                .buttonStyle(.borderedProminent)
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(radius: 2, y: 1)
    }
    
    private func toggleHabit(_ thing: Thing) {
        let today = getToday()
        
        if today.things.contains(thing) {
            // Un-complete
            today.things.removeAll { $0 == thing }
            today.totalPoints = max(0, today.totalPoints - thing.difficulty.points)
            
            thing.totalCompletions = max(0, thing.totalCompletions - 1)
            thing.streakCount = max(0, thing.streakCount - 1)
            // Note: We intentionally do NOT decrement userProfile.totalHabitsCompleted
            // so the all-time total remains unaffected.
        } else {
            // Complete
            today.things.append(thing)
            today.totalPoints += thing.difficulty.points
            
            thing.totalCompletions += 1
            thing.streakCount += 1
            
            userProfile.totalHabitsCompleted += 1
            userProfile.addPoints(thing.difficulty.points)
            checkAchievements()
        }
        
        thing.lastUpdated = Date()
        try? context.save()
    }
    
    private func deleteThing(_ thing: Thing) {
        let today = getToday()
        let wasCompleted = today.things.contains(thing)
        let backup = DeletedThingBackup(
            title: thing.title,
            category: thing.category,
            difficulty: thing.difficulty,
            isPremium: thing.isPremium,
            streakCount: thing.streakCount,
            totalCompletions: thing.totalCompletions,
            lastUpdated: thing.lastUpdated,
            wasCompletedToday: wasCompleted
        )

        if wasCompleted, let idx = today.things.firstIndex(of: thing) {
            today.things.remove(at: idx)
            // Remove its points from today's total if it was completed today
            today.totalPoints = max(0, today.totalPoints - thing.difficulty.points)
        }

        context.delete(thing)
        try? context.save()

        recentlyDeleted = backup
        showUndoToast = true

        undoTimer?.invalidate()
        undoTimer = Timer.scheduledTimer(withTimeInterval: 3.5, repeats: false) { _ in
            withAnimation { showUndoToast = false }
            recentlyDeleted = nil
        }
    }
    
    private func undoDelete() {
        guard let backup = recentlyDeleted else { return }

        let restored = Thing(title: backup.title)
        restored.title = backup.title
        restored.category = backup.category
        restored.difficulty = backup.difficulty
        restored.isPremium = backup.isPremium
        restored.streakCount = backup.streakCount
        restored.totalCompletions = backup.totalCompletions
        restored.lastUpdated = backup.lastUpdated

        context.insert(restored)

        if backup.wasCompletedToday {
            let today = getToday()
            today.things.append(restored)
            // Re-add the points if it was completed today
            today.totalPoints += restored.difficulty.points
        }

        try? context.save()

        undoTimer?.invalidate()
        undoTimer = nil
        withAnimation { showUndoToast = false }
        recentlyDeleted = nil
    }
    
    private func checkAchievements() {
        if userProfile.streakDays == 7 {
            let achievement = UserProfile.Achievement(
                id: "week_streak",
                title: "Week Warrior",
                description: "Maintained a 7-day streak!",
                icon: "flame.fill",
                pointsReward: 25
            )
            userProfile.unlockAchievement(achievement)
        }
    }
    
    private func getToday() -> Day {
        if let existingToday = today.first {
            return existingToday
        } else {
            let newToday = Day()
            context.insert(newToday)
            try? context.save()
            return newToday
        }
    }
    
    // Ensure a new "today" is used when the calendar day changes
    private func handleDayBoundaryChangeIfNeeded() {
        let cal = Calendar.autoupdatingCurrent
        let newStart = cal.startOfDay(for: .now)
        guard newStart != startOfToday else { return }
        startOfToday = newStart
        // Touch/ensure today's Day exists so UI reflects the new day's empty completion list
        _ = getToday()
    }
}

// MARK: - Universal White Card Modifier

private struct WhiteCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(backgroundFill)
            )
            // No outlines in either mode
            .shadow(color: shadowColor, radius: 2, y: 1)
    }
    
    private var backgroundFill: Color {
        colorScheme == .light
        ? Color(.systemBackground)            // white
        : Color(.secondarySystemBackground)   // visible grey in dark mode
    }
    
    private var shadowColor: Color {
        colorScheme == .light ? Color.black.opacity(0.06) : .clear
    }
}

extension View {
    func whiteCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(WhiteCard(cornerRadius: cornerRadius))
    }
}

// MARK: - Card/Row Types

struct HabitCard: View {
    let thing: Thing
    let isCompleted: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(thing.title)
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if thing.isPremium {
                            Image(systemName: "crown.fill")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Text(thing.category)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                        
                        Text(thing.difficulty.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color(thing.difficulty.color).opacity(0.1))
                            .cornerRadius(4)
                        
                        if thing.streakCount > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                Text("\(thing.streakCount)")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                        
                        Spacer()
                        
                        Text("+\(thing.difficulty.points)")
                            .font(.caption)
                            .foregroundColor(.green)
                            .bold()
                    }
                }
                
                Spacer()
                
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                    .font(.title2)
                    .foregroundColor(isCompleted ? .blue : .gray)
            }
            .padding()
        }
        .whiteCard(cornerRadius: 20)
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatBadge: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .bold()
                .foregroundColor(.blue)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .whiteCard(cornerRadius: 16)
    }
}

#Preview {
    ThingsView()
}
