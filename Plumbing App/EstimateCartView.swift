
import SwiftUI

struct EstimateCartListView: View {

    @AppStorage(EstimateCartStore.storageKey)
    private var cartsData: Data = Data()

    private var carts: [EstimateCartDraft] {
        let saved = (try? JSONDecoder().decode(
            [String: EstimateCartDraft].self,
            from: cartsData
        )) ?? [:]

        return saved.values.sorted {
            $0.jobDate > $1.jobDate
        }
    }

    var body: some View {
        List {
            if carts.isEmpty {
                ContentUnavailableView(
                    "No Estimate Items Yet",
                    systemImage: "cart",
                    description: Text(
                        "Select a service from the Price Book and add it to a customer job."
                    )
                )
            } else {
                ForEach(carts) { cart in
                    NavigationLink {
                        EstimateCartDetailView(
                            appointmentID: cart.appointmentID
                        )
                    } label: {
                        VStack(
                            alignment: .leading,
                            spacing: 6
                        ) {
                            Text(cart.customerName)
                                .font(.headline)

                            Text(cart.jobName)
                                .font(.subheadline)

                            Text(
                                "\(cart.items.count) item(s)"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            Text(
                                EstimateCartStore.money(
                                    cart.subtotal
                                )
                            )
                            .font(.headline)
                            .foregroundStyle(.blue)
                        }
                        .padding(.vertical, 5)
                    }
                }
            }
        }
        .navigationTitle("Estimate Carts")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EstimateCartDetailView: View {

    let appointmentID: UUID

    @AppStorage(EstimateCartStore.storageKey)
    private var cartsData: Data = Data()

    private var cart: EstimateCartDraft? {
        let saved = (try? JSONDecoder().decode(
            [String: EstimateCartDraft].self,
            from: cartsData
        )) ?? [:]

        return saved[appointmentID.uuidString]
    }

    var body: some View {
        List {
            if let cart = cart {
                Section("Customer Job") {
                    Text(cart.customerName)
                        .font(.headline)

                    Text(cart.jobName)

                    Text(cart.jobDate, style: .date)
                        .foregroundStyle(.secondary)
                }

                Section("Selected Services") {
                    ForEach(cart.items) { item in
                        VStack(
                            alignment: .leading,
                            spacing: 8
                        ) {
                            Text(item.serviceName)
                                .font(.headline)

                            Text(item.servicePath)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(item.pricingOption)
                                .font(.subheadline)

                            if !item.description.isEmpty {
                                Text(item.description)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            HStack {
                                Text(
                                    "\(item.quantity) \(item.unitLabel)"
                                )
                                .font(.caption)

                                Spacer()

                                Text(
                                    EstimateCartStore.money(
                                        item.lineTotal
                                    )
                                )
                                .fontWeight(.semibold)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            EstimateCartStore.removeItem(
                                cart.items[index].id,
                                from: appointmentID
                            )
                        }
                    }
                }

                Section {
                    LabeledContent {
                        Text(
                            EstimateCartStore.money(
                                cart.subtotal
                            )
                        )
                        .font(.title3)
                        .fontWeight(.bold)
                    } label: {
                        Text("Subtotal")
                            .font(.headline)
                    }

                    Text(
                        "Taxes, discounts, and final estimates will be configured later."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            } else {
                ContentUnavailableView(
                    "Cart Is Empty",
                    systemImage: "cart"
                )
            }
        }
        .navigationTitle("Estimate Cart")
        .navigationBarTitleDisplayMode(.inline)
    }
}
