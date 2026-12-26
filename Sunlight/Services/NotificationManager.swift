import Foundation
import Observation
import UserNotifications

enum TanningSessionReminderKind: String, Sendable {
    case safeExposureReached
    case sunscreenReapply

    var title: String {
        switch self {
        case .safeExposureReached:
            return "Safe Sun Time Reached"
        case .sunscreenReapply:
            return "Time to Reapply Sunscreen"
        }
    }

    func body(profile: UserSkinProfile, uvIndex: Double) -> String {
        switch self {
        case .safeExposureReached:
            return "Your \(profile.skinType.title) session reached its safe exposure estimate at UV \(uvIndex.formatted(.number.precision(.fractionLength(1))))."
        case .sunscreenReapply:
            return "Two hours have passed in active sun. Reapply SPF \(profile.normalizedSPF) before continuing."
        }
    }
}

@MainActor
@Observable
final class NotificationManager {
    enum NotificationError: LocalizedError {
        case permissionDenied

        var errorDescription: String? {
            switch self {
            case .permissionDenied:
                return "Notification permission is needed to schedule sunscreen reminders."
            }
        }
    }

    private let center: UNUserNotificationCenter
    private let sessionIdentifier = "uvapp.tanning-session.reminder"

    var authorizationStatus: UNAuthorizationStatus = .notDetermined
    var lastScheduledDate: Date?

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func refreshAuthorizationStatus() async {
        authorizationStatus = await currentSettings().authorizationStatus
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        let granted = (try? await requestSystemAuthorization()) ?? false
        await refreshAuthorizationStatus()
        return granted
    }

    func scheduleTanningReminder(
        after delay: TimeInterval,
        kind: TanningSessionReminderKind,
        profile: UserSkinProfile,
        uvIndex: Double
    ) async throws -> Date {
        if authorizationStatus == .notDetermined {
            _ = await requestAuthorization()
        } else {
            await refreshAuthorizationStatus()
        }

        guard [.authorized, .provisional, .ephemeral].contains(authorizationStatus) else {
            throw NotificationError.permissionDenied
        }

        cancelPendingTanningReminder()

        let triggerDelay = max(5, delay)
        let content = UNMutableNotificationContent()
        content.title = kind.title
        content.body = kind.body(profile: profile, uvIndex: uvIndex)
        content.sound = .default
        content.threadIdentifier = "tanning-session"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: triggerDelay, repeats: false)
        let request = UNNotificationRequest(identifier: sessionIdentifier, content: content, trigger: trigger)

        try await add(request)

        let scheduledDate = Date().addingTimeInterval(triggerDelay)
        lastScheduledDate = scheduledDate
        return scheduledDate
    }

    func cancelPendingTanningReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [sessionIdentifier])
        lastScheduledDate = nil
    }

    private func currentSettings() async -> UNNotificationSettings {
        await withCheckedContinuation { continuation in
            center.getNotificationSettings { settings in
                continuation.resume(returning: settings)
            }
        }
    }

    private func requestSystemAuthorization() async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: granted)
                }
            }
        }
    }

    private func add(_ request: UNNotificationRequest) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            center.add(request) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
}
