
import Foundation

// MARK: - Saved Estimate Record

struct FinalizedEstimate: Identifiable, Codable, Equatable {

    var id: UUID
    var appointmentID: UUID

    var estimateNumber: String
    var customerName: String

    var finalizedDate: Date
    var subtotal: Decimal

    var pdfFilename: String

    // New fields for issued estimates.
    // Optional so older saved records remain compatible.
    var revisionNumber: Int? = nil
    var issuedDate: Date? = nil

    var isIssued: Bool {
        issuedDate != nil
    }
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
        details: EstimateDetails,
        issuedEstimateNumber: String? = nil,
        revisionNumber: Int? = nil,
        issuedDate: Date? = nil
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
            estimateNumber: issuedEstimateNumber
                ?? details.estimateNumber,
            customerName: cart.customerName,
            finalizedDate: Date(),
            subtotal: cart.subtotal,
            pdfFilename: filename,
            revisionNumber: revisionNumber,
            issuedDate: issuedDate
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
    
    // MARK: - Issue Official Estimate

    static func issue(
        cart: EstimateCartDraft,
        details: EstimateDetails,
        company: CompanyProfile
    ) throws -> FinalizedEstimate {

        // Validate the customer and estimate items.

        guard !cart.items.isEmpty else {
            throw IssueError.emptyCart
        }

        guard !cart.customerName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty else {
            throw IssueError.missingCustomer
        }

        guard !company.name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty else {
            throw IssueError.missingCompany
        }

        // Find the highest previously issued revision
        // for this appointment.

        let previousIssues = load(
            for: cart.appointmentID
        )

        let highestRevision = previousIssues
            .compactMap { $0.revisionNumber }
            .max() ?? 0

        let nextRevision = highestRevision + 1

        let revisionSuffix = String(
            format: "R%02d",
            nextRevision
        )

        let officialNumber =
            "\(details.estimateNumber)-\(revisionSuffix)"

        let issueDate = Date()

        // Generate a PDF without the DRAFT heading.

        let temporaryURL = try EstimatePDFGenerator.generate(
            cart: cart,
            company: company,
            issuedEstimateNumber: officialNumber,
            issuedDate: issueDate
        )

        defer {
            try? FileManager.default.removeItem(
                at: temporaryURL
            )
        }

        // Preserve the issued document as its own file.

        return try finalize(
            pdfURL: temporaryURL,
            cart: cart,
            details: details,
            issuedEstimateNumber: officialNumber,
            revisionNumber: nextRevision,
            issuedDate: issueDate
        )
    }

    // MARK: - Issue Validation Errors

    enum IssueError: LocalizedError {
        case emptyCart
        case missingCustomer
        case missingCompany

        var errorDescription: String? {
            switch self {
            case .emptyCart:
                return "Add at least one item before issuing an estimate."

            case .missingCustomer:
                return "Enter a customer name before issuing an estimate."

            case .missingCompany:
                return "Enter the business name in Company Settings."
            }
        }
    }
}
