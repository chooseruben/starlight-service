
import SwiftUI

struct EstimateApprovalView: View {

    let estimate: FinalizedEstimate

    @Environment(\.dismiss) private var dismiss

    @State private var existingRecord: EstimateApprovalRecord?
    @State private var selectedStatus: EstimateApprovalStatus?
    @State private var notes = ""
    @State private var showingSaveConfirmation = false
    @State private var showingSignaturePad = false
    @State private var pendingSignatureData: Data?


    @FocusState private var notesFocused: Bool

    var body: some View {
        Form {

            // MARK: - Estimate Information

            Section("Estimate Information") {

                LabeledContent(
                    "Estimate Number",
                    value: estimate.estimateNumber
                )

                LabeledContent(
                    "Customer",
                    value: estimate.customerName
                )

                LabeledContent {
                    Text(
                        EstimateCartStore.money(
                            estimate.subtotal
                        )
                    )
                } label: {
                    Text("Estimate Total")
                }

                LabeledContent(
                    "Revision",
                    value: String(
                        estimate.revisionNumber ?? 1
                    )
                )
            }

            // MARK: - Current Decision

            Section("Customer Decision") {

                if let record = existingRecord {

                    Label(
                        record.status.rawValue,
                        systemImage:
                            record.status == .approved
                            ? "checkmark.circle.fill"
                            : "xmark.circle.fill"
                    )
                    .foregroundStyle(
                        record.status == .approved
                        ? .green
                        : .red
                    )

                    Text(
                        record.recordedDate,
                        format: .dateTime
                            .month(.abbreviated)
                            .day()
                            .year()
                            .hour()
                            .minute()
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                } else {

                    Label(
                        "Awaiting Customer Decision",
                        systemImage: "clock"
                    )
                    .foregroundStyle(.secondary)
                }
            }

            // MARK: - Record Decision

            Section {
                Button {
                    selectedStatus = .approved
                    showingSaveConfirmation = true
                } label: {
                    Label(
                        "Record Approval",
                        systemImage: "checkmark.circle.fill"
                    )
                    .foregroundStyle(.green)
                }
                
                .disabled(
                    existingRecord?.signatureData != nil ||
                    pendingSignatureData != nil
                )

                Button {
                    selectedStatus = .declined
                    showingSaveConfirmation = true
                } label: {
                    Label(
                        "Record Decline",
                        systemImage: "xmark.circle.fill"
                    )
                    .foregroundStyle(.red)
                }
                
                .disabled(
                    existingRecord?.signatureData != nil ||
                    pendingSignatureData != nil
                )

            } header: {
                Text("Record Customer Decision")
            } footer: {
                Text(
                    "Only record a decision the customer has " +
                    "actually communicated. This is a manual " +
                    "business record, not a verified signature."
                )
            }
            
            // MARK: - Customer Signature

            Section {
                if let signatureData = existingRecord?.signatureData,
                   let image = UIImage(data: signatureData) {

                    VStack(alignment: .leading, spacing: 10) {
                        Label(
                            "Signed Approval Recorded",
                            systemImage: "checkmark.seal.fill"
                        )
                        .foregroundStyle(.green)

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 130)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 10)
                            )

                        Text("This signature belongs to this estimate revision.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                } else {

                    Button {
                        showingSignaturePad = true
                    } label: {
                        Label(
                            pendingSignatureData == nil
                                ? "Capture Customer Signature"
                                : "Replace Signature",
                            systemImage: "signature"
                        )
                    }

                    if let signatureData = pendingSignatureData,
                       let image = UIImage(data: signatureData) {

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 130)
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 10)
                            )

                        Text("Signature captured but not yet saved.")
                            .font(.caption)
                            .foregroundStyle(.orange)

                        Button {
                            selectedStatus = .approved
                            showingSaveConfirmation = true
                        } label: {
                            Label(
                                "Confirm Signed Approval",
                                systemImage: "checkmark.seal.fill"
                            )
                            .foregroundStyle(.green)
                        }

                        Button(role: .destructive) {
                            pendingSignatureData = nil
                        } label: {
                            Label(
                                "Discard Signature",
                                systemImage: "trash"
                            )
                        }
                    }
                }

            } header: {
                Text("Customer Signature")
            } footer: {
                Text(
                    "The customer should review the exact issued estimate " +
                    "and agree to its terms before signing. " +
                    "A captured signature is not saved until approval is confirmed."
                )
            }


            // MARK: - Decision Notes

            Section {
                TextEditor(text: $notes)
                    .frame(minHeight: 110)
                    .focused($notesFocused)
            } header: {
                Text("Decision Notes")
            } footer: {
                Text(
                    "Optional: record when and how the " +
                    "customer communicated their decision."
                )
            }
        }
        .navigationTitle("Customer Approval")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()

                Button("Done") {
                    notesFocused = false
                }
            }
        }
        .onAppear {
            loadApproval()
        }
        
        .sheet(isPresented: $showingSignaturePad) {
            CustomerSignatureView(
                customerName: estimate.customerName
            ) { signatureData in
                pendingSignatureData = signatureData
            }
        }

        .confirmationDialog(
            "Record Customer Decision?",
            isPresented: $showingSaveConfirmation,
            titleVisibility: .visible
        ) {
            Button("Confirm & Save") {
                saveDecision()
            }

            Button("Cancel", role: .cancel) {
                selectedStatus = nil
            }

        } message: {
            Text(
                "This records a manually reported customer " +
                "decision for this specific estimate revision. " +
                "It does not capture a customer signature."
            )
        }
    }

    // MARK: - Load Approval

    private func loadApproval() {

        let record = EstimateApprovalStore.load(
            for: estimate.id
        )

        existingRecord = record
        notes = record?.notes ?? ""
    }

    // MARK: - Save Decision

    // MARK: - Save Decision

    private func saveDecision() {

        guard let selectedStatus else {
            return
        }

        // Do not overwrite an existing signed approval.
        guard existingRecord?.signatureData == nil else {
            return
        }

        let signatureToSave: Data? =
            selectedStatus == .approved
                ? pendingSignatureData
                : nil

        let record = EstimateApprovalRecord(
            id: existingRecord?.id ?? UUID(),
            finalizedEstimateID: estimate.id,
            customerName: estimate.customerName,
            status: selectedStatus,
            recordedDate: Date(),
            notes: notes,
            signatureData: signatureToSave
        )

        EstimateApprovalStore.save(record)

        existingRecord = record
        self.selectedStatus = nil
        pendingSignatureData = nil
        notesFocused = false
    }
}
