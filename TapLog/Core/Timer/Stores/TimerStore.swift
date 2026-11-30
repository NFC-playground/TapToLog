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

    private let defaults: UserDefaults

    private enum Keys {
        static let startedAt  = "activeTimer.startedAt"
        static let activityId = "activeTimer.activityId"
        static let userId     = "activeTimer.userId"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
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
}
