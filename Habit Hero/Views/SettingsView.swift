//
//  SettingsView.swift
//  Habit Hero App
//

import SwiftUI
import SwiftData
import UIKit

private struct IdentifiedURL: Identifiable {
    let id = UUID()
    let url: URL
}

struct SettingsView: View {

    // MARK: - Model
    @Environment(\.modelContext) private var context
    @Query private var userProfiles: [UserProfile]
    @Query private var things: [Thing]
    @Query private var days: [Day]

    // MARK: - State
    @StateObject private var exporter = DataExportController()   // <- uses your controller
    @State private var showPremiumUpgrade = false
    @State private var showCustomGoalSheet = false
    @State private var customGoalText: String = ""
    @State private var showDeleteConfirmation = false
    @State private var shareItem: IdentifiedURL?
    @State private var showEditNameSheet = false
    @State private var nameDraft: String = ""

    @AppStorage("appTheme") private var appTheme: String = "system"

    // Handy accessor (creates one if missing)
    private var userProfile: UserProfile {
        if let profile = userProfiles.first { return profile }
        let newProfile = UserProfile()
        context.insert(newProfile)
        try? context.save()
        return newProfile
    }

    // MARK: - Body
    var body: some View {
        Group {
            if #available(iOS 26, *) {
                List {
                    headerSection
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)

                    Section("Profile") { profileSection }
                    Section("Premium") { premiumSection }
                    Section("App Settings") { appSettingsSection }
                    Section("Data Management") { dataManagementSection }
                    Section("Support") { supportSection }
                    Section("About") { aboutSection }
                }
                .formStyle(.grouped)
                // Modern navigationBarTitleDisplayMode is default in iOS 26
            } else {
                List {
                    headerSection
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)

                    Section("Profile") { profileSection }
                    Section("Premium") { premiumSection }
                    Section("App Settings") { appSettingsSection }
                    Section("Data Management") { dataManagementSection }
                    Section("Support") { supportSection }
                    Section("About") { aboutSection }
                }
            }
        }
        // Premium sheet
        .sheet(isPresented: $showPremiumUpgrade) {
            PremiumView()
                .presentationDetentsIfAvailable()
        }
        .onChange(of: exporter.exportedURL) { newURL in
            if let url = newURL { shareItem = IdentifiedURL(url: url) }
        }
        // Export share sheet — only presents when URL exists
        .sheet(item: $shareItem) { item in
            ShareLink(item: item.url) {
                VStack(spacing: 12) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.largeTitle)
                    Text("Share your CSV export")
                        .font(.headline)
                    Text(item.url.lastPathComponent)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .presentationDetentsIfAvailable()
        }
        // Custom daily goal entry
        .sheet(isPresented: $showCustomGoalSheet) {
            NavigationView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Set Daily Goal")
                        .font(.headline)
                    TextField("Number of habits", text: $customGoalText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .onAppear {
                            customGoalText = String(userProfile.preferences.dailyGoal)
                        }
                    Spacer()
                }
                .padding()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { showCustomGoalSheet = false }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            if let val = Int(customGoalText.trimmingCharacters(in: .whitespacesAndNewlines)), val >= 1 {
                                userProfile.preferences.dailyGoal = val
                                try? context.save()
                                showCustomGoalSheet = false
                            }
                        }
                    }
                }
            }
            .presentationDetentsIfAvailable()
        }
        
        // Edit Name sheet
        .sheet(isPresented: $showEditNameSheet) {
            NavigationView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Edit Display Name")
                        .font(.headline)

                    TextField("Your name", text: $nameDraft)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                        .submitLabel(.done)

                    Spacer()
                }
                .padding()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { showEditNameSheet = false }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            let trimmed = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                            userProfile.username = trimmed.isEmpty ? "User" : trimmed
                            try? context.save()
                            showEditNameSheet = false
                        }
                        .disabled(nameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetentsIfAvailable()
        }
        
        // Delete confirmation
        .alert("Delete All Data", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) { deleteAllData() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will permanently delete all your habits, progress, and data. This action cannot be undone.")
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Settings")
                .font(.largeTitle).bold()
            Text("Manage your profile, preferences and data.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title)
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text(userProfile.username.isEmpty ? "User" : userProfile.username)
                        .font(.headline).bold()
                    Text("Level \(userProfile.level) • \(userProfile.totalPoints) points")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if userProfile.isPremium {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                }
                
                Divider()

                Button(action: {
                    nameDraft = userProfile.username.isEmpty ? "" : userProfile.username
                    showEditNameSheet = true
                }) {
                    HStack {
                        Image(systemName: "pencil")
                        Text("Change Name")
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
                .buttonStyle(.plain)
                
            }

            // Progress to next level
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress to Level \(userProfile.level + 1)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(userProfile.experiencePoints)/\(userProfile.experienceToNextLevel)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                ProgressView(value: userProfile.progressToNextLevel)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            }
        }
        .padding(.vertical, 8)
    }

    private var premiumSection: some View {
        VStack(spacing: 12) {
            if userProfile.isPremium {
                HStack {
                    Image(systemName: "crown.fill").foregroundColor(.yellow)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Premium Active").font(.subheadline).bold()
                        if let expiryDate = userProfile.subscriptionExpiryDate {
                            Text("Expires: \(expiryDate, style: .date)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                }
            } else {
                Button(action: { showPremiumUpgrade = true }) {
                    HStack {
                        Image(systemName: "crown.fill").foregroundColor(.yellow)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Upgrade to Premium").font(.subheadline).bold()
                            Text("Unlock unlimited habits and advanced features")
                                .font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var appSettingsSection: some View {
        Group {
            // Theme, Notifications, Daily Goal, Show Streaks (unchanged)
            // ... existing code unchanged ...
            HStack(spacing: 12) {
                Image(systemName: "paintbrush.fill")
                Text("Theme")
                    .alignmentGuide(.firstTextBaseline) { d in d[.firstTextBaseline] }
                Spacer()
                if #available(iOS 26, *) {
                    Menu {
                        Button {
                            appTheme = "system"
                            userProfile.preferences.theme = .system
                            try? context.save()
                        } label: {
                            HStack { Text("System"); if appTheme == "system" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                        Button {
                            appTheme = "light"
                            userProfile.preferences.theme = .light
                            try? context.save()
                        } label: {
                            HStack { Text("Light"); if appTheme == "light" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                        Button {
                            appTheme = "dark"
                            userProfile.preferences.theme = .dark
                            try? context.save()
                        } label: {
                            HStack { Text("Dark"); if appTheme == "dark" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(appTheme.capitalized)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(.tertiarySystemFill))
                        )
                        .contentShape(Rectangle())
                    }
                    .menuActionDismissBehavior(.automatic)
                    .menuStyle(.button)
                } else {
                    Menu {
                        Button {
                            appTheme = "system"
                            userProfile.preferences.theme = .system
                            try? context.save()
                        } label: {
                            HStack { Text("System"); if appTheme == "system" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                        Button {
                            appTheme = "light"
                            userProfile.preferences.theme = .light
                            try? context.save()
                        } label: {
                            HStack { Text("Light"); if appTheme == "light" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                        Button {
                            appTheme = "dark"
                            userProfile.preferences.theme = .dark
                            try? context.save()
                        } label: {
                            HStack { Text("Dark"); if appTheme == "dark" { Spacer(minLength: 8); Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(appTheme.capitalized)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(.tertiarySystemFill))
                        )
                        .contentShape(Rectangle())
                    }
                    .menuActionDismissBehavior(.automatic)
                }
            }
            .alignmentGuide(.firstTextBaseline) { d in d[.firstTextBaseline] }

            HStack {
                Image(systemName: "bell.fill")
                Text("Notifications")
                Spacer()
                Toggle("", isOn: Binding(
                    get: { userProfile.preferences.notificationsEnabled },
                    set: { newValue in
                        userProfile.preferences.notificationsEnabled = newValue
                        try? context.save()
                    }
                ))
                .applyModernToggleStyleIfAvailable()
            }

            HStack {
                Image(systemName: "target")
                Text("Daily Goal")
                Spacer()
                if #available(iOS 26, *) {
                    Menu {
                        ForEach(1...5, id: \.self) { n in
                            Button {
                                userProfile.preferences.dailyGoal = n
                                try? context.save()
                            } label: {
                                HStack {
                                    Text("\(n) \(n == 1 ? "habit" : "habits")")
                                    if userProfile.preferences.dailyGoal == n {
                                        Spacer(minLength: 8)
                                        Image(systemName: "checkmark").foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        Button {
                            customGoalText = String(userProfile.preferences.dailyGoal)
                            showCustomGoalSheet = true
                        } label: { Text("Custom…") }
                    } label: {
                        HStack(spacing: 8) {
                            Text("\(userProfile.preferences.dailyGoal) \(userProfile.preferences.dailyGoal == 1 ? "habit" : "habits")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(.tertiarySystemFill))
                        )
                        .contentShape(Rectangle())
                    }
                    .menuActionDismissBehavior(.automatic)
                    .menuStyle(.button)
                } else {
                    Menu {
                        ForEach(1...5, id: \.self) { n in
                            Button {
                                userProfile.preferences.dailyGoal = n
                                try? context.save()
                            } label: {
                                HStack {
                                    Text("\(n) \(n == 1 ? "habit" : "habits")")
                                    if userProfile.preferences.dailyGoal == n {
                                        Spacer(minLength: 8)
                                        Image(systemName: "checkmark").foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        Button {
                            customGoalText = String(userProfile.preferences.dailyGoal)
                            showCustomGoalSheet = true
                        } label: { Text("Custom…") }
                    } label: {
                        HStack(spacing: 8) {
                            Text("\(userProfile.preferences.dailyGoal) \(userProfile.preferences.dailyGoal == 1 ? "habit" : "habits")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(.tertiarySystemFill))
                        )
                        .contentShape(Rectangle())
                    }
                    .menuActionDismissBehavior(.automatic)
                }
            }

            HStack {
                Image(systemName: "flame.fill")
                Text("Show Streaks")
                Spacer()
                Toggle("", isOn: Binding(
                    get: { userProfile.preferences.showStreaks },
                    set: { newValue in
                        userProfile.preferences.showStreaks = newValue
                        try? context.save()
                    }
                ))
                .applyModernToggleStyleIfAvailable()
            }
        }
    }

    private var dataManagementSection: some View {
        Group {
            Button(action: {
                exporter.exportCSV(
                    profile: userProfiles.first,
                    things: things,
                    days: days
                )
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Export Data")
                    Spacer()
                    Image(systemName: "chevron.right").foregroundColor(.gray)
                }
            }
            .buttonStyle(.plain)

            Button(action: { showDeleteConfirmation = true }) {
                HStack {
                    Image(systemName: "trash.fill").foregroundColor(.red)
                    Text("Delete All Data").foregroundColor(.red)
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var supportSection: some View {
        Group {
            if let reviewURL = URL(string: "https://apps.apple.com/gb/app/habit-hero-daily-quests/id6751962274") {
                Link(destination: reviewURL) {
                    HStack {
                        Image(systemName: "star.bubble")
                        Text("Rate the app")
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
            }

            let shareURL = URL(string: "https://apps.apple.com/gb/app/habit-hero-daily-quests/id6751962274")!
            ShareLink(item: shareURL) {
                HStack {
                    Image(systemName: "arrowshape.turn.up.right")
                    Text("Recommend the app")
                    Spacer()
                    Image(systemName: "chevron.right").foregroundColor(.gray)
                }
            }

            Button {
                let mailURL = createMailURL()
                if let mailURL, UIApplication.shared.canOpenURL(mailURL) {
                    UIApplication.shared.open(mailURL)
                } else {
                    print("Couldn't open email client")
                }
            } label: {
                HStack {
                    Image(systemName: "envelope")
                    Text("Submit feedback")
                    Spacer()
                    Image(systemName: "chevron.right").foregroundColor(.gray)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var aboutSection: some View {
        Group {
            let privacyURL = URL(string: "https://www.notion.so/lexthepogger/Habit-Hero-Privacy-Policy-2682e6386ba680d68947c4ce68f818d7?source=copy_link")!
            Link(destination: privacyURL) {
                HStack {
                    Image(systemName: "hand.raised")
                    Text("Privacy Policy")
                    Spacer()
                    Image(systemName: "chevron.right").foregroundColor(.gray)
                }
            }

            HStack {
                Image(systemName: "info.circle")
                Text("Version")
                Spacer()
                Text("1.1.0").foregroundColor(.secondary)
            }

            HStack {
                Image(systemName: "chart.bar")
                Text("Data Summary")
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(things.count) habits").font(.caption).foregroundColor(.secondary)
                    Text("\(days.count) days tracked").font(.caption).foregroundColor(.secondary)
                }
            }
        }
    }

    // MARK: - Utils

    private func createMailURL() -> URL? {
        var comps = URLComponents()
        comps.scheme = "mailto"
        comps.path = "apphabithero@gmail.com"
        comps.queryItems = [
            URLQueryItem(name: "subject", value: "Feedback for Habit Hero")
        ]
        return comps.url
    }

    private func deleteAllData() {
        things.forEach { context.delete($0) }
        days.forEach   { context.delete($0) }

        userProfile.totalPoints = 0
        userProfile.level = 1
        userProfile.experiencePoints = 0
        userProfile.streakDays = 0
        userProfile.longestStreak = 0
        userProfile.totalHabitsCompleted = 0
        userProfile.achievements = []
        userProfile.totalMoodsTracked = 0
        userProfile.lastMoodTrackedStartOfDay = nil

        try? context.save()
    }
}

// MARK: - iOS 26 helpers (unchanged)

private extension View {
    @ViewBuilder
    func applyModernToggleStyleIfAvailable() -> some View {
        if #available(iOS 26, *) {
            self.toggleStyle(.automatic)
        } else {
            self
        }
    }
    @ViewBuilder
    func presentationDetentsIfAvailable() -> some View {
        if #available(iOS 26, *) {
            self.presentationDetents([.medium, .large])
        } else {
            self
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Day.self, Thing.self, UserProfile.self], inMemory: true)
}

