//
//  PremiumView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import SwiftUI
import SwiftData

struct PremiumView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query private var userProfiles: [UserProfile]

    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var showConfetti = false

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

    var body: some View {
        NavigationView {
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(spacing: 16) {
                        headerSection
                        featuresSection
                        subscriptionCard
                        purchaseButton
                        termsSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }

                // Toast overlay (appears after activation)
                if showToast {
                    ToastView(message: toastMessage)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(2)
                        .padding(.top, 8)
                }

                // Confetti overlay (Lottie)
                if showConfetti {
                    LottieView(
                        name: "confetti",                 // <-- bundled JSON filename (without .json)
                        loopMode: .playOnce,
                        speed: 1.0,
                        isPlaying: $showConfetti
                    )
                    .allowsHitTesting(false)
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .alert("Activation Error", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)

            Text("Premium is now Free 🎉")
                .font(.title)
                .bold()

            Text("Enjoy all advanced features at no cost — analytics, unlimited habits, exports, custom categories, and more.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .settingsCard()
    }

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Premium Features")
                .font(.headline)
                .bold()

            VStack(spacing: 12) {
                FeatureRow(icon: "infinity", title: "Unlimited Habits", description: "Create as many habits as you want")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Advanced Analytics", description: "Detailed insights and progress tracking")
                FeatureRow(icon: "folder.fill", title: "Custom Categories", description: "Organize habits with custom categories")
                FeatureRow(icon: "square.and.arrow.up", title: "Export Data", description: "Backup and export your progress data")
                FeatureRow(icon: "person.fill.questionmark", title: "Priority Support", description: "Get help when you need it most")
                FeatureRow(icon: "paintbrush.fill", title: "Premium Themes", description: "Beautiful themes and customization options")
                FeatureRow(icon: "xmark.circle", title: "No Ads", description: "Enjoy an ad-free experience")
            }
        }
        .settingsCard()
    }

    /// Single monthly plan with price strikethrough → FREE.
    private var subscriptionCard: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Monthly")
                    .font(.headline)
                    .bold()

                HStack(spacing: 8) {
                    Text("$4.99 / month")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .strikethrough(true, color: .red)

                    Text("FREE")
                        .font(.title3)
                        .bold()
                        .foregroundColor(.green)
                }
            }

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .foregroundColor(.green)
                .font(.title2)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.green.opacity(0.6), lineWidth: 1.5)
        )
    }

    private var purchaseButton: some View {
        VStack(spacing: 12) {
            Button(action: activateFreePremium) {
                HStack {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: userProfile.isPremium ? "checkmark.circle.fill" : "crown.fill")
                    }

                    Text(buttonTitle)
                        .font(.headline)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(userProfile.isPremium ? Color.gray : Color.green)
                .cornerRadius(12)
            }
            .disabled(isPurchasing || userProfile.isPremium)

            Text(userProfile.isPremium ? "Premium is already active on this device." : "No charges. No subscription. Instant access.")
                .font(.caption)
                .foregroundColor(userProfile.isPremium ? .secondary : .green)
        }
    }

    private var termsSection: some View {
        VStack(spacing: 8) {
            Text("By enabling Premium you agree to our Terms of Service and Privacy Policy")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                Button("Terms of Service") {
                    if let url = URL(string: "https://example.com/terms") { openURL(url) }
                }
                .font(.caption)
                .foregroundColor(.blue)

                Button("Privacy Policy") {
                    if let url = URL(string: "https://example.com/privacy") { openURL(url) }
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .settingsCard()
    }

    private var buttonTitle: String {
        if isPurchasing { return "Activating..." }
        return userProfile.isPremium ? "Premium Activated" : "Get Premium (Free)"
    }

    // MARK: - Actions

    /// Instantly grant premium without StoreKit — sets the user as premium and saves.
    private func activateFreePremium() {
        guard !userProfile.isPremium else { return }
        isPurchasing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            userProfile.isPremium = true
            do {
                try context.save()
                // Feedback
                toastMessage = "Premium activated!"
                withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
                    showToast = true
                    showConfetti = true
                }
                // Auto-hide visuals
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation(.easeInOut(duration: 0.25)) { showToast = false }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.easeOut(duration: 0.35)) { showConfetti = false }
                }
            } catch {
                errorMessage = "Failed to save: \(error.localizedDescription)"
                showError = true
            }
            isPurchasing = false
        }
    }
}

// MARK: - Subviews & Helpers

private struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .bold()

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

private struct ToastView: View {
    let message: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.white)
            Text(message)
                .foregroundColor(.white)
                .bold()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.green)
                .shadow(radius: 8)
        )
    }
}

private extension View {
    /// Matches the soft bubble cards used in Settings.
    func settingsCard() -> some View {
        self
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
    }
}

#Preview {
    PremiumView()
        .modelContainer(for: [Day.self, Thing.self, UserProfile.self], inMemory: true)
}
