//
//  ContentView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 27/04/2025.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        TabView {
            NavigationView {
                TodayView()
            }
            .tabItem {
                Text("Daily")
                Image(systemName: "sun.max.fill")
            }
            
            NavigationView {
                ThingsView()
            }
            .tabItem {
                Text("Manage")
                Image(systemName: "list.bullet.circle.fill")
            }
            
            NavigationView {
                AnalyticsView()
            }
            .tabItem {
                Text("Progress")
                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
            }
            
            NavigationView {
                RemindersView()
            }
            .tabItem {
                Text("Reminders")
                Image(systemName: "bell.fill")
            }
            
            NavigationView {
                SettingsView()
            }
            .tabItem {
                Text("Settings")
                Image(systemName: "gearshape.fill")
            }
        }
        .accentColor(.blue)
    }
}

#Preview {
    HomeView()
}
