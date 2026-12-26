import CoreLocation
import Foundation

struct OpenWeatherCacheSnapshot: Codable, Identifiable, Sendable {
    let id: UUID
    let fetchedAt: Date
    let latitude: Double
    let longitude: Double
    let responseData: Data

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

actor OpenWeatherCacheStore {
    private struct Envelope: Codable {
        var snapshots: [OpenWeatherCacheSnapshot]
    }

    private let fileURL: URL
    private let retentionWindow: TimeInterval

    init(
        fileURL: URL = URL.cachesDirectory.appending(path: "openweather-onecall-cache.json"),
        retentionWindow: TimeInterval = 18 * 60 * 60
    ) {
        self.fileURL = fileURL
        self.retentionWindow = retentionWindow
    }

    func latestSnapshot(
        near coordinate: CLLocationCoordinate2D,
        maximumDistance: CLLocationDistance
    ) throws -> OpenWeatherCacheSnapshot? {
        let envelope = try prunedEnvelope()
        let requestedLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)

        return envelope.snapshots
            .filter {
                let snapshotLocation = CLLocation(latitude: $0.latitude, longitude: $0.longitude)
                return snapshotLocation.distance(from: requestedLocation) <= maximumDistance
            }
            .max(by: { $0.fetchedAt < $1.fetchedAt })
    }

    func store(responseData: Data, for coordinate: CLLocationCoordinate2D, fetchedAt: Date) throws {
        var envelope = try prunedEnvelope()
        envelope.snapshots.append(
            OpenWeatherCacheSnapshot(
                id: UUID(),
                fetchedAt: fetchedAt,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                responseData: responseData
            )
        )
        envelope.snapshots.sort(by: { $0.fetchedAt < $1.fetchedAt })
        try save(envelope)
    }

    private func prunedEnvelope(referenceDate: Date = .now) throws -> Envelope {
        var envelope = loadEnvelope()
        let cutoff = referenceDate.addingTimeInterval(-retentionWindow)
        envelope.snapshots.removeAll(where: { $0.fetchedAt < cutoff })
        try save(envelope)
        return envelope
    }

    private func loadEnvelope() -> Envelope {
        guard let data = try? Data(contentsOf: fileURL) else {
            return Envelope(snapshots: [])
        }

        guard let envelope = try? JSONDecoder().decode(Envelope.self, from: data) else {
            return Envelope(snapshots: [])
        }

        return envelope
    }

    private func save(_ envelope: Envelope) throws {
        let directoryURL = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(envelope)
        try data.write(to: fileURL, options: .atomic)
    }
}
