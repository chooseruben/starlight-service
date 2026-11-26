
import SwiftUI

struct PriceEditorView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var draft: ServicePrices

    let onSave: (ServicePrices) -> Void

    init(
        prices: ServicePrices,
        onSave: @escaping (ServicePrices) -> Void
    ) {
        _draft = State(initialValue: prices)
        self.onSave = onSave
    }

    private var pricesAreValid: Bool {
        PriceBookPricingStore.isValidPrice(draft.basic) &&
        PriceBookPricingStore.isValidPrice(draft.standard) &&
        PriceBookPricingStore.isValidPrice(draft.premium)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    priceField(
                        "Basic",
                        value: $draft.basic
                    )

                    priceField(
                        "Standard",
                        value: $draft.standard
                    )

                    priceField(
                        "Premium",
                        value: $draft.premium
                    )
                } header: {
                    Text("Service Pricing")
                } footer: {
                    Text(
                        "Enter amounts in USD without a dollar sign. Leave a field blank if the price hasn't been set. Use up to two decimal places."
                    )
                }

                if !pricesAreValid {
                    Section {
                        Label(
                            "Enter valid prices, such as 250 or 250.50.",
                            systemImage: "exclamationmark.triangle"
                        )
                        .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Edit Pricing")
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
                    .disabled(!pricesAreValid)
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
