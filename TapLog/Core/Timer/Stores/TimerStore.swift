//
//  TimerStore.swift
//  TapLog
//
//  Created by Sheena Kaw on 11/29/26.
//

import Foundation
import Combine

@MainActor
final class TimerStore: ObservableObject {

    /// The timer that's running right now, or nil if none.
    @Published private(set) var runningTimer: RunningTimer?
    
    // privtae set is readable by everyone but only changeable inside its own class
    
    @Published private(set) var isSaving = false
    
    @Published var errorMessage: String?

    private let defaults: UserDefaults
    
    private let sessionService: TrackingSessionService

    private enum Keys {
        static let startedAt  = "activeTimer.startedAt"
        static let activityId = "activeTimer.activityId"
        static let userId     = "activeTimer.userId"
    }

    init(defaults: UserDefaults = .standard, sessionService: TrackingSessionService? = nil) {
        self.defaults = defaults
        self.sessionService = sessionService ?? TrackingSessionService()
        self.runningTimer = Self.loadSavedTimer(from: defaults)
    }

    /// Rebuild the running timer from what's saved on the phone.
    private static func loadSavedTimer(from defaults: UserDefaults) -> RunningTimer? {
        guard let startedAt = defaults.object(forKey: Keys.startedAt) as? Double,
              let activityId = defaults.string(forKey: Keys.activityId).flatMap(UUID.init(uuidString:)),
              let userId = defaults.string(forKey: Keys.userId).flatMap(UUID.init(uuidString:))
        else { return nil }

        return RunningTimer(
            activityId: activityId,
            userId: userId,
            startedAt: Date(timeIntervalSince1970: startedAt)
        )
    }
    // MARK: - Start / Clear

      /// Start a new timer and save it so it survives the app closing.
      func start(activityId: UUID, userId: UUID) {
          let timer = RunningTimer(activityId: activityId, userId: userId, startedAt: .now)

          defaults.set(timer.startedAt.timeIntervalSince1970, forKey: Keys.startedAt)
          defaults.set(timer.activityId.uuidString, forKey: Keys.activityId)
          defaults.set(timer.userId.uuidString, forKey: Keys.userId)

          runningTimer = timer
      }

      /// Forget the running timer, both in memory and on disk.
      func clear() {
          defaults.removeObject(forKey: Keys.startedAt)
          defaults.removeObject(forKey: Keys.activityId)
          defaults.removeObject(forKey: Keys.userId)

          runningTimer = nil
      }
    
    @discardableResult
    // homeview will use the bool bnut the NFC caller might not so we want the result to be discardable
    func stop() async -> Bool {
        // stop the timer when there is a currently running timer and we are not saving anything
        guard let timer = runningTimer, !isSaving
        else { return false }
        
        isSaving = true
        defer { isSaving = false }
        
        do {
            _ = try await sessionService.createSession(
                userId: timer.userId,
                activityId: timer.activityId,
                nfcTagId: nil,
                date: timer.startedAt,
                duration: Date.now.timeIntervalSince(timer.startedAt)
            )
            // erases in-progress timer from UserDefaults (disk) and
            clear()
            return true
        }
        catch {
            errorMessage = "\(error.localizedDescription) Your timer is still running. Tap stop and Try again"
            return false
        }
    }

}
