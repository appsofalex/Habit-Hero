//
//  UserProfile.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import Foundation
import SwiftData

@Model
class UserProfile: Identifiable {
    
    var id = UUID().uuidString
    var username: String = ""
    var totalPoints: Int = 0
    var level: Int = 1
    var experiencePoints: Int = 0
    var isPremium: Bool = false
    var subscriptionType: SubscriptionType = UserProfile.SubscriptionType.free
    var subscriptionExpiryDate: Date?
    var createdAt: Date = Date()
    var lastLoginDate: Date = Date()
    var streakDays: Int = 0
    var longestStreak: Int = 0
    var totalHabitsCompleted: Int = 0
    var achievements: [Achievement] = []
    var preferences: UserPreferences = UserPreferences()
    
    // Cumulative mood tracking (once per calendar day)
    var totalMoodsTracked: Int = 0
    var lastMoodTrackedStartOfDay: Date? = nil
    
    init() {
        
    }
    
    enum SubscriptionType: String, CaseIterable, Codable {
        case free = "Free"
        case monthly = "Monthly"
        case yearly = "Yearly"
        case lifetime = "Lifetime"
        
        var price: Double {
            switch self {
            case .free: return 0.0
            case .monthly: return 4.99
            case .yearly: return 39.99
            case .lifetime: return 99.99
            }
        }
        
        var features: [String] {
            switch self {
            case .free:
                return [
                    "Basic habit tracking",
                    "Daily reminders",
                    "Basic analytics"
                ]
            case .monthly, .yearly, .lifetime:
                return [
                    "Unlimited habits",
                    "Advanced analytics",
                    "Custom categories",
                    "Export data",
                    "Priority support",
                    "No ads",
                    "Premium themes"
                ]
            }
        }
    }
    
    struct UserPreferences: Codable {
        var theme: Theme = .system
        var notificationsEnabled: Bool = true
        var dailyGoal: Int = 3
        var weeklyGoal: Int = 15
        var showStreaks: Bool = true
        var showPoints: Bool = true
        var autoBackup: Bool = false
        
        enum Theme: String, CaseIterable, Codable {
            case light = "Light"
            case dark = "Dark"
            case system = "System"
        }
    }
    
    struct Achievement: Codable {
        var id: String
        var title: String
        var description: String
        var icon: String
        var unlockedDate: Date
        var pointsReward: Int
        
        init(id: String, title: String, description: String, icon: String, pointsReward: Int) {
            self.id = id
            self.title = title
            self.description = description
            self.icon = icon
            self.unlockedDate = Date()
            self.pointsReward = pointsReward
        }
    }
    
    // MARK: - Computed Properties
    
    var experienceToNextLevel: Int {
        return level * 100
    }
    
    var progressToNextLevel: Double {
        return Double(experiencePoints) / Double(experienceToNextLevel)
    }
    
    var canAccessPremiumFeatures: Bool {
        return isPremium || subscriptionType != .free
    }
    
    // MARK: - Methods
    
    func addPoints(_ points: Int) {
        totalPoints += points
        experiencePoints += points
        
        // Check for level up
        while experiencePoints >= experienceToNextLevel {
            levelUp()
        }
    }
    
    private func levelUp() {
        level += 1
        experiencePoints -= experienceToNextLevel
    }
    
    func updateStreak() {
        streakDays += 1
        if streakDays > longestStreak {
            longestStreak = streakDays
        }
    }
    
    func resetStreak() {
        streakDays = 0
    }
    
    func unlockAchievement(_ achievement: Achievement) {
        if !achievements.contains(where: { $0.id == achievement.id }) {
            achievements.append(achievement)
            addPoints(achievement.pointsReward)
        }
    }
}

