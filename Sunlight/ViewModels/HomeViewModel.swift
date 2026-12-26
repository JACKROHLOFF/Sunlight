import CoreLocation
import Foundation
import Observation
import UserNotifications

@MainActor
@Observable
final class HomeViewModel {
    struct ErrorState: Identifiable {
        enum RecoveryAction {
            case openSettings

            var buttonTitle: String {
                "Open Settings"
            }
        }

        let id = UUID()
        let title: String
        let message: String
        let recoveryAction: RecoveryAction?
    }

    private var hasLoadedOnce = false
    private var countdownTimer: Timer?
    private var autoRefreshTask: Task<Void, Never>?

    let locationManager: LocationManager
    let notificationManager: NotificationManager
    private let uvDataService: UVDataServicing

    var uvData: UVData?
    var isLoading = false
    var errorState: ErrorState?
    var now = Date()

    // Tanning session state
    var selectedSkinType: FitzpatrickSkinType = .iii
    var spfLevel = 30
    var isSessionActive = false
    var sessionEndsAt: Date?
    var sessionReminderKind: TanningSessionReminderKind?

    init(
        locationManager: LocationManager? = nil,
        notificationManager: NotificationManager? = nil,
        uvDataService: UVDataServicing? = nil
    ) {
        self.locationManager = locationManager ?? LocationManager()
        self.notificationManager = notificationManager ?? NotificationManager()
        self.uvDataService = uvDataService ?? UVDataService()
    }

    // MARK: - Computed Properties

    var activeProfile: UserSkinProfile {
        UserSkinProfile(skinType: selectedSkinType, spfLevel: spfLevel)
    }

    var currentUV: Double {
        uvData?.currentUV ?? 0
    }

    var currentCategory: UVCategory {
        uvData?.currentCategory ?? .low
    }

    var maxUV: Double {
        uvData?.maxUV ?? 0
    }

    var historicalReadings: [UVData.HourlyReading] {
        uvData?.historicalReadings ?? []
    }

    var hourlyForecast: [UVData.HourlyReading] {
        uvData?.next12Hours(from: now) ?? []
    }

    var peakForecastReading: UVData.HourlyReading? {
        uvData?.hourlyForecast.max(by: { $0.uvIndex < $1.uvIndex })
    }

    var safeExposureMinutes: Int {
        activeProfile.safeExposureMinutes(at: currentUV)
    }

    var locationLabel: String {
        guard let coordinate = locationManager.currentCoordinate else {
            return "Locating…"
        }
        return "\(coordinate.latitude.formatted(.number.precision(.fractionLength(2))))°, \(coordinate.longitude.formatted(.number.precision(.fractionLength(2))))°"
    }

    var sunProgress: Double {
        uvData?.sunProgress(at: now) ?? 0
    }

    var nextMeaningfulReading: UVData.HourlyReading? {
        hourlyForecast.first(where: { $0.uvIndex > 0.2 })
    }

    var daylightWindowText: String {
        guard let uvData else { return "--" }
        return "\(uvData.sunrise.formatted(date: .omitted, time: .shortened)) – \(uvData.sunset.formatted(date: .omitted, time: .shortened))"
    }

    var forecastHeadline: String {
        guard let peakForecastReading else {
            return "Forecast updates when data arrives."
        }
        let peakTime = peakForecastReading.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated)))
        return "Peak UV reaches \(peakForecastReading.uvIndex.formatted(.number.precision(.fractionLength(1)))) around \(peakTime)."
    }

    var forecastDetail: String {
        guard peakForecastReading != nil else {
            return "Pull to refresh after location access is granted."
        }
        let trend = shortTrendDescription
        if currentUV <= 0.2, let nextMeaningfulReading {
            let resumeTime = nextMeaningfulReading.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated)))
            return "UV is quiet now. Rises near \(resumeTime), then \(trend.lowercased())"
        }
        return trend
    }

    // MARK: - Tanning Session

    var sessionCountdownText: String? {
        guard isSessionActive, let sessionEndsAt else { return nil }
        let remaining = max(0, Int(sessionEndsAt.timeIntervalSince(now)))
        let minutes = remaining / 60
        let seconds = remaining % 60
        return "\(minutes)m \(seconds)s remaining"
    }

    var reminderDescription: String {
        guard currentUV > 0 else {
            return "UV is minimal right now — session timer will activate when daylight UV returns."
        }
        if safeExposureMinutes <= 120 {
            return "Reminder fires when your estimated safe exposure window ends."
        }
        return "Reminder fires in 2 hours so you can reapply sunscreen."
    }

    var notificationStatusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return "Alerts Ready"
        case .denied:
            return "Alerts Off"
        case .notDetermined:
            return "Enable Alerts"
        @unknown default:
            return "Unknown"
        }
    }

    var notificationsAuthorized: Bool {
        [.authorized, .provisional, .ephemeral].contains(notificationManager.authorizationStatus)
    }

    var canStartSession: Bool {
        uvData != nil && currentUV > 0.2
    }

    /// Estimated minutes until a sunburn for unprotected skin at current UV.
    var burnTimeMinutes: Int? {
        guard currentUV > 0.2 else { return nil }
        let erythemalIrradiance = currentUV * 0.025
        let seconds = selectedSkinType.minimalErythemalDose / erythemalIrradiance
        return max(1, Int((seconds / 60).rounded(.down)))
    }

    // MARK: - Actions

    func loadIfNeeded() async {
        guard !hasLoadedOnce else { return }
        hasLoadedOnce = true
        await refresh()
        startAutoRefreshLoop()
    }

    func refresh() async {
        isLoading = true
        errorState = nil
        now = Date()

        defer { isLoading = false }

        do {
            await notificationManager.refreshAuthorizationStatus()
            let coordinate = try await locationManager.currentLocation()
            uvData = try await uvDataService.fetchUVData(for: coordinate)
        } catch {
            present(error)
        }
    }

    func requestLocationPermission() {
        locationManager.requestAuthorization()
    }

    func requestNotificationPermission() async {
        _ = await notificationManager.requestAuthorization()
    }

    func toggleTanningSession() async {
        if isSessionActive {
            endTanningSession()
        } else {
            await startTanningSession()
        }
    }

    // MARK: - Private

    private func startTanningSession() async {
        guard canStartSession else {
            errorState = ErrorState(
                title: "Cannot Start Session",
                message: "A tanning session requires daylight UV above zero.",
                recoveryAction: nil
            )
            return
        }

        let reminderKind: TanningSessionReminderKind = safeExposureMinutes <= 120 ? .safeExposureReached : .sunscreenReapply

        do {
            let scheduledDate = try await notificationManager.scheduleTanningReminder(
                after: activeProfile.reminderDelay(at: currentUV),
                kind: reminderKind,
                profile: activeProfile,
                uvIndex: currentUV
            )
            sessionEndsAt = scheduledDate
            sessionReminderKind = reminderKind
            isSessionActive = true
            now = Date()
            startCountdownTimer()
        } catch {
            errorState = ErrorState(title: "Session Error", message: error.localizedDescription, recoveryAction: nil)
        }
    }

    func endTanningSession() {
        notificationManager.cancelPendingTanningReminder()
        clearSessionState()
    }

    private func clearSessionState() {
        isSessionActive = false
        sessionEndsAt = nil
        sessionReminderKind = nil
        stopCountdownTimer()
    }

    private func startCountdownTimer() {
        stopCountdownTimer()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.now = Date()
                if let sessionEndsAt = self.sessionEndsAt, self.now >= sessionEndsAt {
                    self.clearSessionState()
                }
            }
        }
    }

    private func stopCountdownTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    private func startAutoRefreshLoop() {
        guard autoRefreshTask == nil else { return }

        autoRefreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_800_000_000_000)
                guard !Task.isCancelled else { return }
                await self?.refresh()
            }
        }
    }

    private func present(_ error: Error) {
        if let locationError = error as? LocationManager.LocationError {
            switch locationError {
            case .servicesDisabled:
                errorState = ErrorState(title: "Location Off", message: locationError.localizedDescription, recoveryAction: .openSettings)
            case .permissionDenied:
                errorState = ErrorState(title: "Location Needed", message: locationError.localizedDescription, recoveryAction: .openSettings)
            case .unableToDetermineLocation:
                errorState = ErrorState(title: "Location Unavailable", message: locationError.localizedDescription, recoveryAction: nil)
            }
            return
        }

        if let serviceError = error as? UVDataServiceError {
            errorState = ErrorState(title: "Refresh Failed", message: serviceError.localizedDescription, recoveryAction: nil)
            return
        }

        errorState = ErrorState(title: "Refresh Failed", message: error.localizedDescription, recoveryAction: nil)
    }

    private var shortTrendDescription: String {
        let nextHours = hourlyForecast.prefix(4).map(\.uvIndex)
        guard let finalValue = nextHours.last else {
            return "Trend data loads with the next UV refresh."
        }
        let delta = finalValue - currentUV
        if delta > 1 { return "UV climbs through the next few hours before easing." }
        if delta < -1 { return "UV is easing off through the next few hours." }
        return "UV stays fairly steady through the near-term forecast."
    }
}
