//
//  SettingsView.swift
//  TapLog
//
//  Created by Sheena Kaw on 10/22/26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var timerStore: TimerStore
    
    @State private var showingClearConfirmation = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    LabeledContent("Signed in as", value: authManager.currentUserEmail ?? "—")
                    Button("Sign Out", role: .destructive) {
                        Task {
                            do {
                                try await authManager.signOut()
                                // Only reached if sign-out succeeded.
                                timerStore.clear()
                            } catch {
                                // Sign-out failed: the user is still signed in, so keep their timer.
                                // AuthManager.signOut() already stored the error in authManager.errorMessage.
                            }
                        }
                    }
                }
                // list of activities
                Section("Tracking") {
                    NavigationLink {
                        ManageActivitiesView()
                    } label: {
                        Label("Activities", systemImage: "list.bullet")
                    }
                }
                
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthManager())
        .environmentObject(ActivityStore())
        .environmentObject(TimerStore())
}
