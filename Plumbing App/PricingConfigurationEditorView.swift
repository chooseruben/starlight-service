
import SwiftUI

struct PricingConfigurationEditorView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var draft: ServicePricingConfiguration

    let onSave: (ServicePricingConfiguration) -> Void

    init(
        configuration: ServicePricingConfiguration,
        onSave: @escaping (ServicePricingConfiguration) -> Void
    ) {
        _draft = State(initialValue: configuration)
        self.onSave = onSave
    }

    private var isValid: Bool {
        switch draft.type {
        case .threeTiers:
            return true

        case .single:
            return PriceBookPricingStore.isValidPrice(
                draft.singlePrice
            )

        case .measured:
            return PriceBookPricingStore.isValidPrice(
                draft.rate
            )
        }
    }

    var body: some View {
        NavigationStack {
            Form {

                Section {
                    Picker("Pricing Type", selection: $draft.type) {
                        ForEach(ServicePricingType.allCases) { type in
                            Text(type.rawValue)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Select Pricing Type")
                } footer: {
                    Text(
                        "Each service can have its own pricing system."
                    )
                }

                switch draft.type {

                case .single:
                    Section("Fixed Service Price") {
                        priceField(
                            "Service Price",
                            value: $draft.singlePrice
                        )
                    }

                case .threeTiers:
                    Section {
                        Text(
                            "Basic, Standard, and Premium prices are edited on the service page."
                        )
                        .foregroundStyle(.secondary)
                    } header: {
                        Text("Three Pricing Options")
                    }

                case .measured:
                    Section {
                        Picker(
                            "Measurement Unit",
                            selection: $draft.unit
                        ) {
                            ForEach(MeasurementUnit.allCases) { unit in
                                Text(unit.rawValue)
                                    .tag(unit)
                            }
                        }

                        priceField(
                            "Rate per Unit",
                            value: $draft.rate
                        )
                    } header: {
                        Text("Measured Pricing")
                    } footer: {
                        Text(
                            "Enter the rate for one unit. The app will multiply it by the quantity entered."
                        )
                    }
                }

                if !isValid {
                    Section {
                        Label(
                            "Enter a valid amount, such as 150 or 150.50.",
                            systemImage: "exclamationmark.triangle"
                        )
                        .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Pricing Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private func priceField(
        _ title: String,
        value: Binding<String>
    ) -> some View {
        HStack {
            Text(title)

            Spacer()

            Text("$")
                .foregroundStyle(.secondary)

            TextField("Not set", text: value)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 125)
        }
    }
}
