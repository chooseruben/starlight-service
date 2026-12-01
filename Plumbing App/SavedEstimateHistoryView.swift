
import SwiftUI

struct SavedEstimateHistoryView: View {

    let appointmentID: UUID

    @AppStorage(FinalizedEstimateStore.storageKey)
    private var savedEstimatesData: Data = Data()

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

    var body: some View {
        List {
            if savedEstimates.isEmpty {
                ContentUnavailableView(
                    "No Saved Estimates",
                    systemImage: "doc.text",
                    description: Text(
                        "Save a PDF snapshot from the Estimate Cart to see it here."
                    )
                )
            } else {
                Section("Saved PDF Copies") {
                    ForEach(savedEstimates) { estimate in

                        Button {
                            openEstimate(estimate)
                        } label: {
                            HStack(spacing: 12) {

                                Image(systemName: "doc.text.fill")
                                    .font(.title2)
                                    .foregroundStyle(.blue)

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

                                    Text("Saved Draft Copy")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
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
                    }
                }
            }
        }
        .navigationTitle("Saved Estimates")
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
