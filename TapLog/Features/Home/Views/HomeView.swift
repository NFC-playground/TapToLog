//
//  HomeView.swift
//  TapLog
//
//  Created by Elissa Alarmani on 10/21/26.
//

import SwiftUI
import Foundation

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var activityStore: ActivityStore
    @EnvironmentObject var timerStore: TimerStore
    @StateObject private var sessionService = TrackingSessionService()
    
    @State private var selectedActivityId: UUID?
    @State private var showingAddActivity = false
    
    /// Completed sessions for the summaries, newest first.
    @State private var sessions: [TrackingSessionDTO] = []
    
    // MARK: - Derived state
    
    // swfit executes the following code and returns a RunningTimer or Nil
    private var runningTimer: RunningTimer? {
        guard let timer = timerStore.runningTimer,
              timer.userId == authManager.currentUserId
                else { return nil }
        return timer }

/// The activity the running timer is tracking.
/// gets the activity that matches the currently stored activity
private var runningActivity: ActivityDTO? {
    activityStore.activities.first { $0.id == runningTimer?.activityId }
}

private var selectedActivity: ActivityDTO? {
    activityStore.activities.first { $0.id == selectedActivityId }
}

private var todayTotal: TimeInterval {
    SessionStats.totalDuration(
        of: sessions,
        since: SessionStats.startOfToday(),
        activityId: selectedActivityId
    )
}

private var weekTotal: TimeInterval {
    SessionStats.totalDuration(
        of: sessions,
        since: SessionStats.startOfWeek(),
        activityId: selectedActivityId
    )
}

private var recentSessions: [TrackingSessionDTO] {
    Array(SessionStats.sessions(sessions, for: selectedActivityId).prefix(5))
}

// MARK: - Body

var body: some View {
    NavigationStack {
        // Group applies the navigationTitle, onChange functions to both views inside
        Group {
            // there is a current running timer
            if let runningTimer {
                RunningTimerView(
                    activityName: runningActivity?.name ?? "Unknown activity",
                    startedAt: runningTimer.startedAt,
                    isSaving: timerStore.isSaving,
                    onStop: {Task {await stopTimer()} }
                )
            } else {
                idleView
            }
        }
        
        .navigationTitle("Home")
        // Runs on first appear and whenever the list changes, so the
        // picker always points at a real activity.
        .onChange(of: activityStore.activities, initial: true) {
            ensureValidSelection()
        }
        .task {
            await loadSessions()
        }
        .newActivityAlert(isPresented: $showingAddActivity)
        .alert("Something Went Wrong", isPresented: Binding(
            get: { activityStore.errorMessage != nil },
            set: { if !$0 { activityStore.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            Text(activityStore.errorMessage ?? "")
        }
        .alert("Couldn't Save Session", isPresented: Binding(
            get: { timerStore.errorMessage != nil },
            set: { if !$0 { timerStore.errorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            Text(timerStore.errorMessage ?? "")
        }
    }
}

// MARK: - Idle

private var idleView: some View {
    ScrollView {
        VStack(spacing: 32) {
            startSection
            summarySection
        }
        .padding()
    }
    .refreshable {
        await loadSessions()
    }
}

private var startSection: some View {
    VStack(spacing: 16) {
        Text("No active timer")
            .font(.headline)
        Text("Tap your NFC to start")
            .foregroundStyle(.secondary)
        
        if activityStore.activities.isEmpty {
            Text("Add an activity to start tracking.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Add Activity", systemImage: "plus") {
                showingAddActivity = true
            }
            .buttonStyle(.bordered)
        } else {
            Picker("Activity", selection: $selectedActivityId) {
                ForEach(activityStore.activities) { activity in
                    Text(activity.name).tag(UUID?.some(activity.id))
                }
            }
            Button("New Activity", systemImage: "plus") {
                showingAddActivity = true
            }
            .font(.footnote)
        }
        
        Button("Start") {
            startTimer()
        }
        .buttonStyle(.borderedProminent)
        .disabled(selectedActivityId == nil)
    }
}

private var summarySection: some View {
    VStack(alignment: .leading, spacing: 16) {
        Text(selectedActivity?.name ?? "All activities")
            .font(.headline)
        
        HStack(spacing: 12) {
            statCard(title: "Today", seconds: todayTotal)
            statCard(title: "This week", seconds: weekTotal)
        }
        Text("Recent")
            .font(.headline)
        
        if recentSessions.isEmpty {
            Text("No sessions for \(selectedActivity?.name ?? "this activity") yet.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            ForEach(recentSessions) { session in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.activity?.name ?? "Unknown activity")
                        Text(session.date, format: .dateTime.month().day().hour().minute())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(DurationFormat.short(session.duration))
                        .monospacedDigit()
                }
                .padding(.vertical, 4)
            }
        }
    }
}

private func statCard(title: String, seconds: TimeInterval) -> some View {
    VStack(alignment: .leading, spacing: 4) {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        Text(DurationFormat.short(seconds))
            .font(.title2.bold())
            .monospacedDigit()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding()
    .background(Color(.systemGray6))
    .clipShape(RoundedRectangle(cornerRadius: 12))
}

// MARK: - Actions

private func startTimer() {
    guard let selectedActivityId,
          let userId = authManager.currentUserId
            else { return }
    timerStore.start(activityId: selectedActivityId, userId: userId)
}

private func stopTimer() async {
    let saved = await timerStore.stop()
    if saved {
        await loadSessions()
    }
}


/// Keep the picker pointing at an activity that exists; default to the first one.
private func ensureValidSelection() {
    if selectedActivity == nil {
        selectedActivityId = activityStore.activities.first?.id
    }
}

// MARK: - Data

private func loadSessions() async {
    guard let userId = authManager.currentUserId else { return }
    do {
        sessions = try await sessionService.fetchSessions(forUserId: userId)
    } catch {
        // Summaries are a nice-to-have; keep the screen usable if this fails.
        print("❌ Error loading sessions for summaries: \(error)")
    }
}
}

#Preview {
    HomeView()
        .environmentObject(AuthManager())
        .environmentObject(ActivityStore())
        .environmentObject(TimerStore())
}
