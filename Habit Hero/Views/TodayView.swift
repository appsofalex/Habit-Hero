import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var context

    @Query(filter: Day.currentDayPredicate(), sort: \.date) private var today: [Day]
    @Query private var userProfiles: [UserProfile]
    @Query private var things: [Thing]

    // State caches
    @State private var todayRef: Day? = nil
    @State private var userProfile: UserProfile? = nil

    @State private var selectedMood: Day.Mood = .neutral
    @State private var isMoodExpanded: Bool = true
    @State private var moodIndex: Double = 0
    @State private var moodCloseWorkItem: DispatchWorkItem? = nil

    @State private var lastScrollY: CGFloat = 0
    @State private var hideTabBar = false

    @State private var notesLocal: String = ""
    @State private var saveNotesWork: DispatchWorkItem?

    @State private var showAddThingSheet = false

    var body: some View {
        ScrollView {
            GeometryReader { proxy in
                Color.clear
                    .preference(key: ScrollYPreferenceKey.self,
                                value: proxy.frame(in: .named("todayScroll")).minY)
            }
            .frame(height: 0)

            VStack(alignment: .leading, spacing: 24) {
                headerSection
                moodSection
                habitsSection
                progressSummary
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .onPreferenceChange(ScrollYPreferenceKey.self) { y in
                let delta = y - lastScrollY
                if delta < -6 { hideTabBar = true }
                if delta > 6  { hideTabBar = false }
                lastScrollY = y
            }
            .enableNativeTabBarMinimize()
        }
        .coordinateSpace(name: "todayScroll")
        .toolbar(hideTabBar ? .hidden : .visible, for: .tabBar)
        .animation(.easeInOut(duration: 0.22), value: hideTabBar)
        .task {
            // Fetch-or-create Day
            if let d = today.first {
                todayRef = d
            } else {
                let new = Day()
                new.mood = .neutral
                context.insert(new)
                try? context.save()
                todayRef = new
            }

            // Fetch-or-create UserProfile
            if let up = userProfiles.first {
                userProfile = up
            } else {
                let np = UserProfile()
                context.insert(np)
                try? context.save()
                userProfile = np
            }

            // Sync mood controls from model
            let moods = Day.Mood.allCases
            let current = todayRef?.mood ?? .neutral
            selectedMood = current
            if let idx = moods.firstIndex(of: current) {
                moodIndex = Double(idx)
            }
            notesLocal = todayRef?.notes ?? ""
        }
        .sheet(isPresented: $showAddThingSheet) {
            AddThingView()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today")
                        .font(.largeTitle).bold()
                    Text("Try to do things that make you feel positive today.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(todayRef?.totalPoints ?? 0)")
                        .font(.title).bold().foregroundColor(.blue)
                    Text("Points")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
        }
    }

    private var moodSection: some View {
        let moods = Day.Mood.allCases
        let dotWidth: CGFloat = 36
        let spacing: CGFloat = 20
        let sliderWidth = dotWidth * CGFloat(moods.count) + spacing * CGFloat(moods.count - 1)

        return Group {
            if isMoodExpanded {
                ZStack(alignment: .topTrailing) {
                    VStack(spacing: 14) {
                        Text("How are you feeling today?")
                            .font(.headline).bold()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(.primary)

                        Text(selectedMood.emoji)
                            .font(.system(size: 36, weight: .regular))
                            .shadow(color: Color.blue.opacity(0.25), radius: 10)

                        Slider(
                            value: $moodIndex,
                            in: 0...Double(moods.count - 1),
                            step: 1
                        )
                        .tint(.blue)
                        .frame(width: sliderWidth)
                        .onChange(of: moodIndex) { newVal in
                            let idx = Int(round(newVal))
                            let newMood = moods[idx]
                            if newMood != selectedMood {
                                selectedMood = newMood
                                DispatchQueue.main.async {
                                    guard let d = todayRef else { return }
                                    d.mood = newMood
                                    
                                    // Increment cumulative "moods tracked" once per calendar day
                                    if newMood != .neutral, let up = userProfile {
                                        let cal = Calendar.autoupdatingCurrent
                                        let startOfToday = cal.startOfDay(for: Date())
                                        if up.lastMoodTrackedStartOfDay != startOfToday {
                                            up.totalMoodsTracked += 1
                                            up.lastMoodTrackedStartOfDay = startOfToday
                                        }
                                    }
                                    
                                    try? context.save()
                                }
                            }
                            moodCloseWorkItem?.cancel()
                            let work = DispatchWorkItem {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                    isMoodExpanded = false
                                }
                            }
                            moodCloseWorkItem = work
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: work)
                        }
                        .padding(.horizontal, 0)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                        )

                        HStack(spacing: spacing) {
                            ForEach(Array(moods.enumerated()), id: \.offset) { idx, mood in
                                GlassMoodDot(emoji: mood.emoji, isActive: Int(moodIndex) == idx)
                                    .frame(width: dotWidth, height: dotWidth)
                            }
                        }
                        .frame(width: sliderWidth)
                        .padding(.top, 2)
                    }
                    .padding(16)
                    .whiteCard(cornerRadius: 20)

                    if #available(iOS 26, *) {
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                isMoodExpanded = false
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.secondary)
                                .padding(8)
                        }
                        .accessibilityLabel("Close mood tracker")
                        .padding([.top, .trailing], 4)
                    }
                }
            } else {
                HStack(spacing: 10) {
                    Text("Mood").font(.subheadline).foregroundStyle(.secondary)
                    GlassMoodDot(emoji: selectedMood.emoji, isActive: true)
                        .frame(width: 32, height: 32)
                    Text(selectedMood.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Spacer(minLength: 0)
                    Image(systemName: "slider.horizontal.3")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .whiteCard(cornerRadius: 20)
                .onTapGesture {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                        isMoodExpanded = true
                    }
                }
            }
        }
    }

    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's Habits").font(.headline).bold()
                Spacer()
                if !things.isEmpty {
                    Text("\(todayRef?.things.count ?? 0) completed")
                        .font(.subheadline).foregroundColor(.secondary)
                }
            }

            if (todayRef?.things.isEmpty ?? true) && things.isEmpty {
                HStack { Spacer(); emptyState; Spacer() }
            } else if (todayRef?.things.isEmpty ?? true) {
                HStack {
                    Spacer()
                    Text("No habits completed yet today. Tap the checkmarks in the Manage tab to mark them as done!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                }
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(todayRef?.things ?? []) { thing in
                        HabitCompletionCard(thing: thing)
                            .whiteCard(cornerRadius: 20)
                    }
                }
            }
        }
        .padding(12)
        .whiteCard(cornerRadius: 20)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Button(action: { showAddThingSheet = true }) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add a habit")

            Text("No habits yet").font(.headline).bold()

            Text("Add a habit by clicking the + above, or in the Manage tab to get started!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .whiteCard(cornerRadius: 20)
    }

    private var progressSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Summary").font(.headline).bold()

            HStack(spacing: 12) {
                SummaryCard(
                    title: "Points Earned",
                    value: "\(todayRef?.totalPoints ?? 0)",
                    icon: "star.fill",
                    color: .orange
                )
                SummaryCard(
                    title: "Habits Done",
                    value: "\(todayRef?.things.count ?? 0)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
            }

            HStack(spacing: 12) {
                SummaryCard(
                    title: "Current Streak",
                    value: "\(userProfile?.streakDays ?? 0) days",
                    icon: "flame.fill",
                    color: .red
                )
                SummaryCard(
                    title: "Level",
                    value: "\(userProfile?.level ?? 1)",
                    icon: "trophy.fill",
                    color: .yellow
                )
            }
        }
        .padding(12)
        .whiteCard(cornerRadius: 20)
    }

    private func goToManageTab() {
        NotificationCenter.default.post(name: .switchToManageTab, object: nil)
    }
}

// MARK: - Supporting Views/Modifiers (unchanged)

private struct GlassMoodDot: View {
    let emoji: String
    let isActive: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(borderGradient, lineWidth: isActive ? 2 : 1)
                .blendMode(.plusLighter)
        }
        .overlay(Text(emoji).font(.footnote))
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 5)
        .shadow(color: isActive ? Color.blue.opacity(0.25) : .clear, radius: 10)
        .scaleEffect(isActive ? 1.06 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.9), value: isActive)
    }

    private var borderGradient: LinearGradient {
        LinearGradient(colors: [
            Color.white.opacity(0.6),
            Color.white.opacity(0.15)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

private struct ScrollYPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

extension View {
    @ViewBuilder
    func enableNativeTabBarMinimize() -> some View {
        self
    }
}

extension Notification.Name {
    static let switchToManageTab = Notification.Name("switchToManageTab")
}

struct HabitCompletionCard: View {
    let thing: Thing
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(thing.title).font(.subheadline).bold()
                HStack(spacing: 8) {
                    Text(thing.category)
                        .font(.caption)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1)).cornerRadius(4)
                    Text(thing.difficulty.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color(thing.difficulty.color).opacity(0.1))
                        .cornerRadius(4)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("+\(thing.difficulty.points)")
                    .font(.caption).foregroundColor(.green).bold()
                Text("points").font(.caption2).foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.title2).foregroundColor(color)
            Text(value).font(.title3).bold()
            Text(title).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .whiteCard(cornerRadius: 20)
    }
}

