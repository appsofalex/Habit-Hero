//
//  AddThingView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import SwiftUI
import SwiftData

struct AddThingView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var userProfiles: [UserProfile]
    
    @State private var thingTitle = ""
    @State private var thingDescription = ""
    @State private var selectedCategory = "General"
    @State private var selectedDifficulty = Thing.Difficulty.easy
    @State private var isPremium = false
    @State private var customCategory = ""
    @State private var showCustomCategory = false
    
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
    
    private var existingCategories: [String] {
        let categories = ["General", "Health", "Fitness", "Learning", "Work", "Social", "Hobbies", "Mindfulness"]
        return categories
    }
    
    private var canAddPremiumHabit: Bool {
        return userProfile.canAccessPremiumFeatures
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Basic Information
                Section("Basic Information") {
                    TextField("Habit name", text: $thingTitle)
                    
                    TextField("Description (optional)", text: $thingDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Category Selection
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(existingCategories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                        Text("Custom").tag("Custom")
                    }
                    .onChange(of: selectedCategory) { newValue in
                        if newValue == "Custom" {
                            showCustomCategory = true
                        }
                    }
                    
                    if showCustomCategory {
                        TextField("Custom category name", text: $customCategory)
                    }
                }
                
                // Difficulty Selection
                Section("Difficulty") {
                    Picker("Difficulty", selection: $selectedDifficulty) {
                        ForEach(Thing.Difficulty.allCases, id: \.self) { difficulty in
                            HStack {
                                Text(difficulty.rawValue)
                                Spacer()
                                Text("+\(difficulty.points) points")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            .tag(difficulty)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                
                // Premium Features
                if userProfile.canAccessPremiumFeatures {
                    Section("Premium Features") {
                        Toggle("Premium Habit", isOn: $isPremium)
                        
                        if isPremium {
                            Text("Premium habits get special tracking and analytics")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Preview
                if !thingTitle.isEmpty {
                    Section("Preview") {
                        HabitPreviewCard(
                            title: thingTitle,
                            description: thingDescription,
                            category: selectedCategory == "Custom" ? customCategory : selectedCategory,
                            difficulty: selectedDifficulty,
                            isPremium: isPremium
                        )
                    }
                }
            }
            .navigationTitle("Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addThing()
                    }
                    .disabled(thingTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    func addThing() {
        let cleanedTitle = thingTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedDescription = thingDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedCustom = customCategory.trimmingCharacters(in: .whitespacesAndNewlines)

        let finalCategory: String
        if selectedCategory == "Custom" {
            finalCategory = cleanedCustom.isEmpty ? "General" : cleanedCustom
        } else {
            finalCategory = selectedCategory
        }

        let newThing = Thing(
            title: cleanedTitle,
            thingDescription: cleanedDescription,
            category: finalCategory,
            difficulty: selectedDifficulty,
            isPremium: isPremium && userProfile.canAccessPremiumFeatures
        )
        newThing.isHidden = false // make sure it appears in lists that exclude hidden

        context.insert(newThing)
        do {
            try context.save()
        } catch {
            // Optional: log or surface an error toast
            print("Failed to save Thing: \(error)")
        }

        // Reset + dismiss
        thingTitle = ""
        thingDescription = ""
        selectedCategory = "General"
        selectedDifficulty = .easy
        isPremium = false
        customCategory = ""
        showCustomCategory = false

        dismiss()
    }
}

struct HabitPreviewCard: View {
    let title: String
    let description: String
    let category: String
    let difficulty: Thing.Difficulty
    let isPremium: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                    .bold()
                
                Spacer()
                
                if isPremium {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                }
            }
            
            if !description.isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 8) {
                Text(category)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                
                Text(difficulty.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color(difficulty.color).opacity(0.1))
                    .cornerRadius(4)
                
                Spacer()
                
                Text("+\(difficulty.points) points")
                    .font(.caption)
                    .foregroundColor(.green)
                    .bold()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    AddThingView()
}
