
import Foundation

// MARK: - Saved Estimate Record

struct FinalizedEstimate: Identifiable, Codable, Equatable {

    var id: UUID
    var appointmentID: UUID

    var estimateNumber: String
    var customerName: String

    var finalizedDate: Date

    var subtotal: Decimal

    // The stored PDF filename
    var pdfFilename: String
}

// MARK: - Finalized Estimate Storage

enum FinalizedEstimateStore {

    static let storageKey = "starLightFinalizedEstimatesV1"

    // MARK: - Load Saved Records

    static func loadAll() -> [FinalizedEstimate] {

        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return []
        }

        return (
            try? JSONDecoder().decode(
                [FinalizedEstimate].self,
                from: data
            )
        ) ?? []
    }

    // MARK: - Get Estimates for a Job

    static func load(
        for appointmentID: UUID
    ) -> [FinalizedEstimate] {

        loadAll()
            .filter {
                $0.appointmentID == appointmentID
            }
            .sorted {
                $0.finalizedDate > $1.finalizedDate
            }
    }

    // MARK: - PDF Storage Directory

    private static func estimatesDirectory() throws -> URL {

        let supportDirectory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        let directory = supportDirectory
            .appendingPathComponent(
                "FinalizedEstimates",
                isDirectory: true
            )

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        return directory
    }

    // MARK: - Finalize Estimate

    static func finalize(
        pdfURL: URL,
        cart: EstimateCartDraft,
        details: EstimateDetails
    ) throws -> FinalizedEstimate {

        let id = UUID()

        let filename = "Estimate-\(id.uuidString).pdf"

        let destination = try estimatesDirectory()
            .appendingPathComponent(filename)

        // Save the exact PDF bytes that were generated.
        let pdfData = try Data(contentsOf: pdfURL)

        try pdfData.write(
            to: destination,
            options: .atomic
        )

        let record = FinalizedEstimate(
            id: id,
            appointmentID: cart.appointmentID,
            estimateNumber: details.estimateNumber,
            customerName: cart.customerName,
            finalizedDate: Date(),
            subtotal: cart.subtotal,
            pdfFilename: filename
        )

        var records = loadAll()
        records.append(record)

        do {
            let encoded = try JSONEncoder().encode(records)

            UserDefaults.standard.set(
                encoded,
                forKey: storageKey
            )
        } catch {
            try? FileManager.default.removeItem(
                at: destination
            )
            throw error
        }

        return record
    }

    // MARK: - Open Saved PDF

    static func pdfURL(
        for estimate: FinalizedEstimate
    ) throws -> URL {

        let url = try estimatesDirectory()
            .appendingPathComponent(
                estimate.pdfFilename
            )

        guard FileManager.default.fileExists(
            atPath: url.path
        ) else {
            throw CocoaError(.fileNoSuchFile)
        }

        return url
    }
}
