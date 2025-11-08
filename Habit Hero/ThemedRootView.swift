//
//  ThemedRootView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 26/08/2025.
//

import SwiftUI

private final class SplashState: ObservableObject {
    // Only true on cold app launch
    @Published var shouldShowSplash: Bool = true
}

struct ThemedRootView: View {
    @AppStorage("appTheme") private var appTheme: String = "system"
    @StateObject private var splashState = SplashState()

    private var colorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil        // system
        }
    }

    var body: some View {
        ZStack {
            HomeView()
                .preferredColorScheme(colorScheme)

            if splashState.shouldShowSplash {
                SplashScreenView()
                    .transition(.opacity)
                    .zIndex(99)
            }
        }
        .onAppear {
            // Show splash only if not yet hidden this launch
            if splashState.shouldShowSplash {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        splashState.shouldShowSplash = false
                    }
                }
            }
        }
    }
}

private struct SplashScreenView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: "sparkles")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                Text("Habit Hero")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Daily Quests")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
        }
    }
}
