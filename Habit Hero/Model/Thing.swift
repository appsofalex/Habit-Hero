//
//  Thing.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import Foundation
import SwiftData

@Model
class Thing: Identifiable {
 
    var id: String = UUID().uuidString
    var title: String = ""
    var thingDescription: String = ""
    var category: String = "General"
    var difficulty: Difficulty = Thing.Difficulty.easy
    var isHidden: Bool = false
    var isPremium: Bool = false
    var lastUpdated: Date = Date()
    var createdAt: Date = Date()
    var streakCount: Int = 0
    var longestStreak: Int = 0
    var totalCompletions: Int = 0
    var targetFrequency: Frequency = Thing.Frequency.daily
    var reminderTime: Date?
    var isReminderEnabled: Bool = false
    
    init(title: String, thingDescription: String = "", category: String = "General", difficulty: Difficulty = .easy, isPremium: Bool = false) {
        self.title = title
        self.thingDescription = thingDescription
        self.category = category
        self.difficulty = difficulty
        self.isPremium = isPremium
    }
    
    enum Difficulty: String, CaseIterable, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        case expert = "Expert"
        
        var color: String {
            switch self {
            case .easy: return "green"
            case .medium: return "orange"
            case .hard: return "red"
            case .expert: return "purple"
            }
        }
        
        var points: Int {
            switch self {
            case .easy: return 1
            case .medium: return 2
            case .hard: return 3
            case .expert: return 5
            }
        }
    }
    
    enum Frequency: String, CaseIterable, Codable {
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
        case custom = "Custom"
    }
}
