
import SwiftUI

struct SavedEstimateHistoryView: View {

    let appointmentID: UUID

    @AppStorage(FinalizedEstimateStore.storageKey)
    private var savedEstimatesData: Data = Data()
    
    @AppStorage(EstimateApprovalStore.storageKey)
    private var approvalsData: Data = Data()


    @State private var selectedPDF: EstimatePDFDocument?
    @State private var showingFileError = false
    @State private var fileErrorMessage = ""

    private var savedEstimates: [FinalizedEstimate] {
        let records = (
            try? JSONDecoder().decode(
                [FinalizedEstimate].self,
                from: savedEstimatesData
            )
        ) ?? []

        return records
            .filter { $0.appointmentID == appointmentID }
            .sorted { $0.finalizedDate > $1.finalizedDate }
    }
    
    // MARK: - Customer Approval Status

    private func approvalStatus(
        for estimate: FinalizedEstimate
    ) -> EstimateApprovalStatus? {

        let records = (
            try? JSONDecoder().decode(
                [String: EstimateApprovalRecord].self,
                from: approvalsData
            )
        ) ?? [:]

        return records[estimate.id.uuidString]?.status
    }


    var body: some View {
        List {
            if savedEstimates.isEmpty {
                ContentUnavailableView(
                    "No Estimates Yet",
                    systemImage: "doc.text",
                    description: Text(
                        "Finalize an estimate from the Estimate Cart to see it here."
                    )
                )

            } else {
                Section("Saved PDF Copies") {
                    ForEach(savedEstimates) { estimate in

                        Button {
                            openEstimate(estimate)
                        } label: {
                            HStack(spacing: 12) {

                                Image(
                                    systemName: estimate.isIssued
                                        ? "checkmark.seal.fill"
                                        : "doc.text.fill"
                                )
                                .font(.title2)
                                .foregroundStyle(
                                    estimate.isIssued ? .green : .gray
                                )


                                VStack(
                                    alignment: .leading,
                                    spacing: 5
                                ) {
                                    Text(estimate.estimateNumber)
                                        .font(.headline)

                                    Text(
                                        estimate.finalizedDate,
                                        format: .dateTime
                                            .month(.abbreviated)
                                            .day()
                                            .year()
                                            .hour()
                                            .minute()
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                    if estimate.isIssued {

                                        HStack(spacing: 5) {
                                            Image(systemName: "checkmark.circle.fill")

                                            Text(
                                                "Issued Estimate · Revision \(estimate.revisionNumber ?? 1)"
                                            )
                                        }
                                        .font(.caption2)
                                        .foregroundStyle(.green)

                                    } else {

                                        Text("Saved Draft Snapshot")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }

                                }

                                Spacer()

                                Text(
                                    EstimateCartStore.money(
                                        estimate.subtotal
                                    )
                                )
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        
                        // MARK: - Customer Approval

                        if estimate.isIssued {

                            HStack(spacing: 8) {

                                if let status = approvalStatus(for: estimate) {

                                    Image(
                                        systemName: status == .approved
                                            ? "checkmark.circle.fill"
                                            : "xmark.circle.fill"
                                    )
                                    .foregroundStyle(
                                        status == .approved ? .green : .red
                                    )

                                    Text(status.rawValue)
                                        .foregroundStyle(
                                            status == .approved ? .green : .red
                                        )

                                } else {

                                    Image(systemName: "clock")
                                        .foregroundStyle(.secondary)

                                    Text("Awaiting Customer Decision")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .font(.caption)

                            NavigationLink {
                                EstimateApprovalView(estimate: estimate)
                            } label: {
                                Label(
                                    "Customer Approval",
                                    systemImage: "checkmark.shield"
                                )
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                            }
                        }

                    }
                }
            }
        }
        .navigationTitle("Estimate History")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedPDF) { document in
            EstimatePDFPreviewView(url: document.url)
        }
        .alert(
            "Could Not Open PDF",
            isPresented: $showingFileError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(fileErrorMessage)
        }
    }

    private func openEstimate(_ estimate: FinalizedEstimate) {
        do {
            let url = try FinalizedEstimateStore.pdfURL(
                for: estimate
            )

            selectedPDF = EstimatePDFDocument(url: url)

        } catch {
            fileErrorMessage = error.localizedDescription
            showingFileError = true
        }
    }
}
