
import SwiftUI

struct EstimateDetailsEditorView: View {

    let appointmentID: UUID

    @Environment(\.dismiss) private var dismiss

    @State private var details: EstimateDetails
    @FocusState private var isEditingField: Bool


    init(appointmentID: UUID) {
        self.appointmentID = appointmentID

        _details = State(
            initialValue: EstimateDetailsStore.load(
                for: appointmentID
            )
        )
    }
    
// MARK: - Appointment Address

private func appointmentAddress() -> String? {

    guard let data = UserDefaults.standard.data(
        forKey: "savedPlumbingAppointments"
    ),
    let appointments = try? JSONDecoder().decode(
        [PlumbingAppointment].self,
        from: data
    ),
    let appointment = appointments.first(
        where: { $0.id == appointmentID }
    ) else {
        return nil
    }

    return appointment.address
}

    // MARK: - Reload Saved Estimate Details

    private func reloadEstimateDetails() {

        var loadedDetails = EstimateDetailsStore.load(
            for: appointmentID
        )

        // Automatically synchronize with the job address
        // unless a custom estimate address was chosen.

        if loadedDetails.serviceAddressOverridden != true {

            if let jobAddress = appointmentAddress() {
                loadedDetails.serviceAddress = jobAddress
            }
        }

        details = loadedDetails

        print("Estimate details loaded")
        print("Service address:", details.serviceAddress)
        print("Scope of work:", details.scopeOfWork)
}


    var body: some View {
        NavigationStack {
            Form {

                // MARK: - Estimate Information

                Section("Estimate Information") {

                    LabeledContent(
                        "Estimate Number",
                        value: details.estimateNumber
                    )

                    LabeledContent {
                        Text(
                            details.createdDate,
                            style: .date
                        )
                    } label: {
                        Text("Created")
                    }

                    DatePicker(
                        "Valid Until",
                        selection: $details.expirationDate,
                        in: details.createdDate...,
                        displayedComponents: .date
                    )
                }

                // MARK: - Service Address

                Section {
                    TextField(
                        "Enter service address",
                        text: Binding(
                            get: {
                                details.serviceAddress
                            },
                            set: { newValue in
                                details.serviceAddress = newValue
                                details.serviceAddressOverridden = true
                            }
                        ),
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .textInputAutocapitalization(.words)
                    .focused($isEditingField)

                    Button {
                        isEditingField = false

                        if let jobAddress = appointmentAddress() {
                            details.serviceAddress = jobAddress
                            details.serviceAddressOverridden = false
                        }
                    } label: {
                        Label(
                            "Use Appointment Address",
                            systemImage: "arrow.clockwise"
                        )
                    }
                    .disabled(appointmentAddress() == nil)

                } header: {
                    Text("Service Address")
                } footer: {
                    Text(
                        details.serviceAddressOverridden == true
                        ? "Custom address. Changes to the appointment address will not overwrite this value."
                        : "Automatically uses the address saved with this appointment."
                    )
                }


                // MARK: - Scope of Work

                Section {
                    TextEditor(
                        text: $details.scopeOfWork
                    )
                    .frame(minHeight: 110)
                    .focused($isEditingField)
                } header: {
                    Text("Scope of Work")
                } footer: {
                    Text(
                        "Describe the work and services included in this estimate."
                    )
                }

                // MARK: - Exclusions

                Section {
                    TextEditor(
                        text: $details.exclusions
                    )
                    .frame(minHeight: 85)
                    .focused($isEditingField)
                } header: {
                    Text("Exclusions")
                } footer: {
                    Text(
                        "List any work or materials not included in the estimate."
                    )
                }

                // MARK: - Warranty

                Section {
                    TextEditor(
                        text: $details.warranty
                    )
                    .frame(minHeight: 85)
                    .focused($isEditingField)
                } header: {
                    Text("Warranty")
                } footer: {
                    Text(
                        "Enter only the warranty terms your business actually offers."
                    )
                }

                // MARK: - Terms & Conditions

                Section {
                    TextEditor(
                        text: $details.termsAndConditions
                    )
                    .frame(minHeight: 120)
                    .focused($isEditingField)
                } header: {
                    Text("Terms & Conditions")
                } footer: {
                    Text(
                        "Include applicable payment expectations, conditions, or other business policies."
                    )
                }
            }
            .navigationTitle("Estimate Details")
            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }


                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {

                        print("Saving estimate details...")
                        print("Appointment ID:", appointmentID)
                        print("Scope of Work:", details.scopeOfWork)

                        EstimateDetailsStore.save(
                            details,
                            for: appointmentID
                        )

                        let savedDetails = EstimateDetailsStore.load(
                            for: appointmentID
                        )

                        print(
                            "Saved Scope of Work:",
                            savedDetails.scopeOfWork
                        )

                        dismiss()
                    }
                    .fontWeight(.semibold)
                }


                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        isEditingField = false
                    }
                }
            }

            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                reloadEstimateDetails()
            }

        }
    }
}

