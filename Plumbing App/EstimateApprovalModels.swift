
import Foundation

// MARK: - Customer Approval Status

enum EstimateApprovalStatus: String, Codable {
    case approved = "Approved"
    case declined = "Declined"
}

// MARK: - Approval Record

struct EstimateApprovalRecord: Identifiable, Codable {

    var id: UUID = UUID()

    // Links approval to one specific saved estimate
    var finalizedEstimateID: UUID

    var customerName: String

    var status: EstimateApprovalStatus

    var recordedDate: Date = Date()

    var notes: String = ""

    // Reserved for a future captured signature
    var signatureData: Data? = nil
}

// MARK: - Approval Storage

enum EstimateApprovalStore {

    static let storageKey = "starLightEstimateApprovalsV1"

    static func loadAll() -> [String: EstimateApprovalRecord] {

        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (
            try? JSONDecoder().decode(
                [String: EstimateApprovalRecord].self,
                from: data
            )
        ) ?? [:]
    }

    static func load(
        for finalizedEstimateID: UUID
    ) -> EstimateApprovalRecord? {

        loadAll()[finalizedEstimateID.uuidString]
    }

    static func save(
        _ record: EstimateApprovalRecord
    ) {
        var records = loadAll()

        records[record.finalizedEstimateID.uuidString] =
            record

        guard let data = try? JSONEncoder().encode(
            records
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
