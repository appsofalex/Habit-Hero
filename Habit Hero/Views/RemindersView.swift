//
//  RemindersView.swift
//  Habit Hero App
//
//  Created by Alex Walters on 03/05/2025.
//

import SwiftUI
import SwiftData
import UserNotifications

struct RemindersView: View {
    
    // 0 means "no saved time yet"
    @AppStorage("ReminderTime") private var reminderTime: Double = 0
    @AppStorage("RemindersOn") private var isRemindersOn: Bool = false
    
    @State private var selectedDate = Date().addingTimeInterval(86400)
    @State private var isSettingsDialogShowing = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("Reminders")
                    .font(.largeTitle)
                    .bold()
                
                Text("Remind yourself to do something uplifting everyday.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Toggle Section
            VStack(spacing: 16) {
                HStack {
                    Text("Toggle reminders:")
                        .font(.headline)
                    Spacer()
                    Toggle("", isOn: $isRemindersOn)
                }
                .padding()
                .whiteCard(cornerRadius: 20)
                
                if isRemindersOn {
                    HStack {
                        Text("What time?")
                            .font(.headline)
                        Spacer()
                        DatePicker("", selection: $selectedDate, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    .padding()
                    .whiteCard(cornerRadius: 20)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .onAppear {
            // Restore the previously selected time (if any), but DO NOT change the toggle.
            if reminderTime > 0 {
                selectedDate = Date(timeIntervalSince1970: reminderTime)
            }
        }
        .onChange(of: isRemindersOn) { newValue in
            let notificationCenter = UNUserNotificationCenter.current()
            
            if newValue {
                notificationCenter.getNotificationSettings { settings in
                    switch settings.authorizationStatus {
                    case .authorized:
                        // Schedule and persist selected time
                        scheduleNotifications()
                        reminderTime = selectedDate.timeIntervalSince1970
                    case .denied:
                        DispatchQueue.main.async {
                            isRemindersOn = false
                            isSettingsDialogShowing = true
                        }
                    case .notDetermined:
                        requestNotificationPermissions()
                    default:
                        break
                    }
                }
            } else {
                // Turn off: remove pending notifications. We keep the saved time for convenience.
                notificationCenter.removeAllPendingNotificationRequests()
            }
        }
        .onChange(of: selectedDate) { newValue in
            if isRemindersOn {
                scheduleNotifications()
                reminderTime = newValue.timeIntervalSince1970
            }
        }
        .alert(isPresented: $isSettingsDialogShowing) {
            Alert(
                title: Text("Notifications Disabled"),
                message: Text("Reminders won't be sent unless Notifications are allowed. Please allow them in Settings."),
                primaryButton: .default(Text("Go to Settings"), action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }),
                secondaryButton: .cancel()
            )
        }
        // No need to force the toggle on/off here; just persist the chosen time if reminders are on.
        .onDisappear {
            if isRemindersOn {
                reminderTime = selectedDate.timeIntervalSince1970
            }
        }
    }
    
    func requestNotificationPermissions() {
        let notificationCenter = UNUserNotificationCenter.current()
        notificationCenter.requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                scheduleNotifications()
                reminderTime = selectedDate.timeIntervalSince1970
            } else {
                DispatchQueue.main.async {
                    isRemindersOn = false
                    isSettingsDialogShowing = true
                }
            }
            if let error = error {
                print("Error requesting permission: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleNotifications() {
        let content = UNMutableNotificationContent()
        content.title = "Habit Hero"
        content.body = "Don't forget to do something for yourself today!"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = Calendar.current.component(.hour, from: selectedDate)
        dateComponents.minute = Calendar.current.component(.minute, from: selectedDate)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "dailyHabitReminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyHabitReminder"])
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    struct RemindersView_Previews: PreviewProvider {
        static var previews: some View {
            RemindersView()
        }
    }
}
