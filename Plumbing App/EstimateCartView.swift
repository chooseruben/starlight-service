
import SwiftUI

// MARK: - All Estimate Carts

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
                        "Select services from the Price Book to create an estimate cart."
                    )
                )
            } else {
                ForEach(carts) { cart in
                    NavigationLink {
                        EstimateCartDetailView(
                            appointmentID: cart.appointmentID
                        )
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(cart.customerName)
                                .font(.headline)

                            Text(cart.jobName)
                                .font(.subheadline)

                            Text("\(cart.items.count) item(s)")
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

// MARK: - Individual Estimate Cart

struct EstimateCartDetailView: View {

    let appointmentID: UUID

    @AppStorage(EstimateCartStore.storageKey)
    private var cartsData: Data = Data()

    @State private var editingItem: EstimateCartItem?
    @State private var showingCustomItemEditor = false
    @State private var itemPendingDeletion: EstimateCartItem?
    @State private var showingClearCartConfirmation = false
    @State private var pdfPreview: EstimatePDFDocument?
    @State private var showingPDFError = false
    @State private var pdfErrorMessage = ""
    @State private var showingFinalizeConfirmation = false




    private var cart: EstimateCartDraft? {
        let saved = (try? JSONDecoder().decode(
            [String: EstimateCartDraft].self,
            from: cartsData
        )) ?? [:]

        return saved[appointmentID.uuidString]
    }

    private var newCustomItem: EstimateCartItem {
        EstimateCartItem(
            serviceName: "",
            servicePath: "Custom Item",
            pricingOption: "Custom",
            description: "",
            unitPrice: "",
            quantity: "1",
            unitLabel: "Each"
        )
    }

    var body: some View {
        List {
            if let cart = cart {

                // MARK: - Customer Information

                Section("Customer Job") {
                    Text(cart.customerName)
                        .font(.headline)

                    Text(cart.jobName)

                    Text(cart.jobDate, style: .date)
                        .foregroundStyle(.secondary)
                }

                // MARK: - Selected Services

                Section {
                    ForEach(cart.items) { item in
                        HStack(alignment: .center, spacing: 12) {

                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {
                                Text(item.serviceName)
                                    .font(.headline)

                                Text(item.pricingOption)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                if !item.description.isEmpty {
                                    Text(item.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }

                                Text(
                                    "\(item.quantity) \(item.unitLabel) × " +
                                    PriceBookPricingStore.formatted(
                                        item.unitPrice
                                    )
                                )
                                .font(.subheadline)
                            }

                            Spacer(minLength: 8)

                            VStack(alignment: .trailing, spacing: 10) {
                                Text(
                                    EstimateCartStore.money(
                                        item.lineTotal
                                    )
                                )
                                .font(.subheadline)
                                .fontWeight(.semibold)

                                HStack(spacing: 8) {
                                    Button {
                                        editingItem = item
                                    } label: {
                                        Image(systemName: "pencil")
                                            .frame(width: 28, height: 28)
                                    }
                                    .buttonStyle(.bordered)
                                    .accessibilityLabel("Edit \(item.serviceName)")

                                    Button(role: .destructive) {
                                        itemPendingDeletion = item
                                    } label: {
                                        Image(systemName: "trash")
                                            .frame(width: 28, height: 28)
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(.red)
                                    .accessibilityLabel("Delete \(item.serviceName)")
                                }
                            }

                        }
                        .padding(.vertical, 8)
                    }
                    .onDelete { offsets in
                        let itemIDs = offsets.map {
                            cart.items[$0].id
                        }

                        for itemID in itemIDs {
                            EstimateCartStore.removeItem(
                                itemID,
                                from: appointmentID
                            )
                        }
                    }

                    Button {
                        showingCustomItemEditor = true
                    } label: {
                        Label(
                            "Add Custom Item",
                            systemImage: "plus.circle.fill"
                        )
                        .fontWeight(.medium)
                    }
                } header: {
                    Text("Selected Items")
                } footer: {
                    Text(
                        "Tap Edit to adjust a line item. Swipe left to remove an item."
                    )
                }

                // MARK: - Estimate Total

                Section("Estimate Summary") {

                    LabeledContent {
                        Text(
                            EstimateCartStore.money(
                                cart.subtotal
                            )
                        )
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                    } label: {
                        Text("Subtotal")
                            .font(.headline)
                    }

                    Text(
                        "This is a draft subtotal. Taxes and discounts have not been configured yet."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    
                    // MARK: - Edit Estimate Details

                    NavigationLink {
                        EstimateDetailsEditorView(
                            appointmentID: appointmentID
                        )
                    } label: {
                        Label(
                            "Edit Estimate Details",
                            systemImage: "square.and.pencil"
                        )
                        .font(.headline)
                        .foregroundStyle(.blue)
                    }

                    // MARK: - Generate Estimate PDF

                    Button {
                        do {
                            let url = try EstimatePDFGenerator.generate(
                                cart: cart,
                                company: CompanyProfileStore.load()
                            )

                            pdfPreview = EstimatePDFDocument(url: url)

                        } catch {
                            pdfErrorMessage = error.localizedDescription
                            showingPDFError = true
                        }
                    } label: {
                        Label(
                            "Preview Estimate",
                            systemImage: "eye"
                        )

                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 7)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.regular)
                    .disabled(cart.items.isEmpty)
                    .listRowInsets(
                        EdgeInsets(
                            top: 4,
                            leading: 4,
                            bottom: 4,
                            trailing: 4
                        )
                    )
                    .listRowBackground(Color.clear)
                    
                    // MARK: - Finalize Estimate

                    Button {
                        showingFinalizeConfirmation = true
                    } label: {
                        Label(
                            "Finalize Estimate",
                            systemImage: "checkmark.seal.fill"
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 5)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .controlSize(.regular)
                    .disabled(cart.items.isEmpty)
                    .listRowInsets(
                        EdgeInsets(
                            top: 4,
                            leading: 4,
                            bottom: 4,
                            trailing: 4
                        )
                    )
                    .listRowBackground(Color.clear)
                    .confirmationDialog(
                        "Finalize This Estimate?",
                        isPresented: $showingFinalizeConfirmation,
                        titleVisibility: .visible
                    ) {
                        Button("Finalize & Save Estimate") {
                            do {
                                let savedEstimate = try FinalizedEstimateStore.issue(
                                    cart: cart,
                                    details: EstimateDetailsStore.load(
                                        for: appointmentID
                                    ),
                                    company: CompanyProfileStore.load()
                                )

                                let savedURL = try FinalizedEstimateStore.pdfURL(
                                    for: savedEstimate
                                )

                                pdfPreview = EstimatePDFDocument(url: savedURL)

                            } catch {
                                pdfErrorMessage = error.localizedDescription
                                showingPDFError = true
                            }
                        }

                        Button("Cancel", role: .cancel) {}

                    } message: {
                        Text(
                            "This creates a separately saved, numbered estimate PDF. Later changes to the draft will not alter this issued version."
                        )
                    }


                    
                    // MARK: - Saved Estimate History

                    NavigationLink {
                        SavedEstimateHistoryView(
                            appointmentID: appointmentID
                        )
                    } label: {
                        Label(
                            "Estimate History",
                            systemImage: "clock.arrow.circlepath"
                        )
                        .font(.subheadline)
                        .fontWeight(.medium)
                    }


                }

                
                Button(role: .destructive) {
                    showingClearCartConfirmation = true
                } label: {
                    Label(
                        "Clear Entire Cart",
                        systemImage: "trash"
                    )
                    .frame(maxWidth: .infinity)
                }
                .foregroundStyle(.red)


            } else {
                ContentUnavailableView(
                    "Cart Is Empty",
                    systemImage: "cart",
                    description: Text(
                        "Add a service from the Price Book to start a draft estimate."
                    )
                )
            }
        }
        .navigationTitle("Estimate Cart")
        .navigationBarTitleDisplayMode(.inline)

        // Edit an existing item
        .sheet(item: $editingItem) { item in
            EstimateCartItemEditorView(
                item: item
            ) { updated in
                EstimateCartStore.updateItem(
                    updated,
                    in: appointmentID
                )
            }
        }

        // Add a new custom item
        .sheet(isPresented: $showingCustomItemEditor) {
            EstimateCartItemEditorView(
                item: newCustomItem
            ) { newItem in
                EstimateCartStore.addCustomItem(
                    newItem,
                    to: appointmentID
                )
            }
        }
        .alert(
            "Remove Item?",
            isPresented: Binding(
                get: { itemPendingDeletion != nil },
                set: {
                    if !$0 {
                        itemPendingDeletion = nil
                    }
                }
            )
        ) {
            Button("Cancel", role: .cancel) {
                itemPendingDeletion = nil
            }

            Button("Remove", role: .destructive) {
                if let item = itemPendingDeletion {
                    EstimateCartStore.removeItem(
                        item.id,
                        from: appointmentID
                    )
                }

                itemPendingDeletion = nil
            }
        } message: {
            Text(
                "This item will be removed from the draft estimate."
            )
        }

        .confirmationDialog(
            "Clear Entire Cart?",
            isPresented: $showingClearCartConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All Items", role: .destructive) {
                EstimateCartStore.clearCart(
                    for: appointmentID
                )
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text(
                "All items in this draft estimate will be removed. The customer and appointment will not be deleted."
            )
        }
        
        .sheet(item: $pdfPreview) { document in
            EstimatePDFPreviewView(url: document.url)
        }

        .alert(
            "Could Not Generate PDF",
            isPresented: $showingPDFError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(pdfErrorMessage)
        }
    }
}
