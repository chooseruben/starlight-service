
import SwiftUI

struct EstimateCartItemEditorView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var draft: EstimateCartItem

    @FocusState private var activeField: Field?

    let onSave: (EstimateCartItem) -> Void

    private enum Field: Hashable {
        case itemName
        case description
        case quantity
        case price
    }


    init(
        item: EstimateCartItem,
        onSave: @escaping (EstimateCartItem) -> Void
    ) {
        _draft = State(initialValue: item)
        self.onSave = onSave
    }

    private var isCustomItem: Bool {
        draft.pricingOption == "Custom"
    }

    private func validAmount(_ text: String) -> Decimal? {
        guard text.range(
            of: #"^\d+(\.\d{1,2})?$"#,
            options: .regularExpression
        ) != nil else {
            return nil
        }

        return Decimal(
            string: text,
            locale: Locale(identifier: "en_US_POSIX")
        )
    }

    private var isValid: Bool {
        guard let quantity = validAmount(draft.quantity),
              let price = validAmount(draft.unitPrice),
              quantity > 0,
              price >= 0 else {
            return false
        }

        return !draft.serviceName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {

                // MARK: - Item Details

                Section("Item Details") {

                    if isCustomItem {
                        TextField(
                            "Item Name",
                            text: $draft.serviceName
                        )
                        .focused($activeField, equals: .itemName)
                        .submitLabel(.done)
                        .onSubmit {
                            activeField = nil
                        }

                        TextField(
                            "Description (optional)",
                            text: $draft.description,
                            axis: .vertical
                        )
                        .lineLimit(2...5)
                        .focused($activeField, equals: .description)
                        .submitLabel(.done)
                        .onSubmit {
                            activeField = nil
                        }

                    } else {
                        Text(draft.serviceName)
                            .font(.headline)

                        Text(draft.pricingOption)
                            .foregroundStyle(.secondary)

                        if !draft.description.isEmpty {
                            Text(draft.description)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // MARK: - Quantity

                Section {
                    HStack {
                        TextField(
                            "Enter quantity",
                            text: $draft.quantity
                        )
                        .keyboardType(.decimalPad)
                        .font(.title3)
                        .focused($activeField, equals: .quantity)

                        if !draft.quantity.isEmpty {
                            Button {
                                draft.quantity = ""
                                activeField = .quantity
                            } label: {
                                Image(
                                    systemName: "xmark.circle.fill"
                                )
                                .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                        }
                    }

                    LabeledContent(
                        "Unit",
                        value: draft.unitLabel
                    )
                } header: {
                    Text("Quantity")
                }

                // MARK: - Unit Price

                Section("Unit Price") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)

                        TextField(
                            "Enter price",
                            text: $draft.unitPrice
                        )
                        .keyboardType(.decimalPad)
                        .font(.title3)
                        .focused($activeField, equals: .price)

                        if !draft.unitPrice.isEmpty {
                            Button {
                                draft.unitPrice = ""
                                activeField = .price
                            } label: {
                                Image(
                                    systemName: "xmark.circle.fill"
                                )
                                .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }

                // MARK: - Total

                Section("Line Total") {
                    if isValid {
                        Text(
                            EstimateCartStore.money(
                                draft.lineTotal
                            )
                        )
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                    } else {
                        Text("Enter a valid quantity and price.")
                            .foregroundStyle(.orange)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .simultaneousGesture(
                TapGesture().onEnded {
                    activeField = nil
                }
            )
            .navigationTitle(
                isCustomItem ? "Custom Item" : "Edit Cart Item"
            )

            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard isValid else { return }

                        onSave(draft)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        activeField = nil
                    }
                }
            }
        }
    }
}
