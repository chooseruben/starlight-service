
import Foundation

struct EstimateDetails: Codable, Equatable {

    var estimateNumber: String
    var createdDate: Date

    var serviceAddress: String = ""
    var serviceAddressOverridden: Bool? = nil
    var scopeOfWork: String = ""
    var exclusions: String = ""
    var warranty: String = ""
    var termsAndConditions: String = ""
    var expirationDate: Date

    static func new(for appointmentID: UUID) -> EstimateDetails {
        let today = Date()

        let calendar = Calendar.current
        let expiration = calendar.date(
            byAdding: .day,
            value: 30,
            to: today
        ) ?? today

        let year = calendar.component(.year, from: today)

        let identifier = appointmentID.uuidString
            .prefix(8)
            .uppercased()

        return EstimateDetails(
            estimateNumber: "EST-\(year)-\(identifier)",
            createdDate: today,
            expirationDate: expiration
        )
    }
}

// MARK: - Local Estimate Details Storage

enum EstimateDetailsStore {

    static let storageKey = "starLightEstimateDetailsV1"

    static func loadAll() -> [String: EstimateDetails] {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (
            try? JSONDecoder().decode(
                [String: EstimateDetails].self,
                from: data
            )
        ) ?? [:]
    }

    static func load(
        for appointmentID: UUID
    ) -> EstimateDetails {

        let saved = loadAll()

        return saved[appointmentID.uuidString]
            ?? EstimateDetails.new(for: appointmentID)
    }

    static func save(
        _ details: EstimateDetails,
        for appointmentID: UUID
    ) {
        var saved = loadAll()

        saved[appointmentID.uuidString] = details

        guard let data = try? JSONEncoder().encode(saved) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
