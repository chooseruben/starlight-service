
import SwiftUI

struct AddServiceToEstimateView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let item: PriceBookItem
    let path: String
    let prices: ServicePrices
    let descriptions: ServiceDescriptions
    let configuration: ServicePricingConfiguration
    let targetAppointmentID: UUID?
    
    @AppStorage("savedPlumbingAppointments")
    private var appointmentsData: Data = Data()
    
    @State private var selectedAppointmentID: UUID?
    @State private var selectedTier = "Basic"
    @State private var quantityText = "1"
    
    @FocusState private var quantityFocused: Bool
    
    private var appointments: [PlumbingAppointment] {
        let decoded = (try? JSONDecoder().decode(
            [PlumbingAppointment].self,
            from: appointmentsData
        )) ?? []
        
        return decoded
            .filter { $0.status != "Cancelled" }
            .sorted { $0.date > $1.date }
    }
    
    private var selectedAppointment: PlumbingAppointment? {
        let appointmentID = targetAppointmentID
        ?? selectedAppointmentID
        
        return appointments.first {
            $0.id == appointmentID
        }
    }
    
    
    private var selectedPrice: String {
        switch configuration.type {
        case .single:
            return configuration.singlePrice
            
        case .threeTiers:
            switch selectedTier {
            case "Basic":
                return prices.basic
            case "Standard":
                return prices.standard
            default:
                return prices.premium
            }
            
        case .measured:
            return configuration.rate
        }
    }
    
    private var selectedDescription: String {
        switch configuration.type {
        case .threeTiers:
            switch selectedTier {
            case "Basic":
                return descriptions.basic
            case "Standard":
                return descriptions.standard
            default:
                return descriptions.premium
            }
            
        default:
            return descriptions.overview
        }
    }
    
    private var validQuantity: Decimal? {
        guard quantityText.range(
            of: #"^\d+(\.\d{1,2})?$"#,
            options: .regularExpression
        ) != nil,
              let number = Decimal(
                string: quantityText,
                locale: Locale(identifier: "en_US_POSIX")
              ),
              number > 0 else {
            return nil
        }
        
        return number
    }
    
    private var validPrice: Decimal? {
        guard !selectedPrice.isEmpty,
              PriceBookPricingStore.isValidPrice(
                selectedPrice
              ) else {
            return nil
        }
        
        return Decimal(
            string: selectedPrice,
            locale: Locale(identifier: "en_US_POSIX")
        )
    }
    
    private var canAdd: Bool {
        selectedAppointment != nil &&
        validQuantity != nil &&
        validPrice != nil
    }
    
    private var unitLabel: String {
        configuration.type == .measured
        ? configuration.unit.rawValue
        : "Each"
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                // MARK: - Service
                
                Section("Selected Service") {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(item.title)
                            .font(.headline)
                        
                        Text(path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                
                // MARK: - Pricing
                
                Section("Pricing Option") {
                    if configuration.type == .threeTiers {
                        Picker(
                            "Select Package",
                            selection: $selectedTier
                        ) {
                            Text("Basic").tag("Basic")
                            Text("Standard").tag("Standard")
                            Text("Premium").tag("Premium")
                        }
                    } else {
                        LabeledContent(
                            "Pricing Type",
                            value: configuration.type.rawValue
                        )
                    }
                    
                    LabeledContent(
                        "Unit Price",
                        value: PriceBookPricingStore.formatted(
                            selectedPrice
                        )
                    )
                    
                    if !selectedDescription.isEmpty {
                        Text(selectedDescription)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // MARK: - Quantity
                
                Section {
                    HStack(spacing: 12) {
                        TextField(
                            "Enter quantity",
                            text: $quantityText
                        )
                        .font(.title3)
                        .keyboardType(.decimalPad)
                        .focused($quantityFocused)
                        .frame(minHeight: 44)
                        
                        if !quantityText.isEmpty {
                            Button {
                                quantityText = ""
                                quantityFocused = true
                            } label: {
                                Image(
                                    systemName: "xmark.circle.fill"
                                )
                                .foregroundStyle(.secondary)
                                .font(.title3)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Clear quantity")
                        }
                    }
                } header: {
                    Text(
                        configuration.type == .measured
                        ? "Measured Quantity"
                        : "Quantity"
                    )
                } footer: {
                    Text(
                        configuration.type == .measured
                        ? "Enter the amount in \(unitLabel.lowercased()) units."
                        : "Enter the number of units."
                    )
                }
                
                // MARK: - Line Total
                
                Section("Calculated Total") {
                    if let price = validPrice,
                       let quantity = validQuantity {
                        HStack {
                            Text("Line Total")
                                .font(.headline)
                            
                            Spacer()
                            
                            Text(
                                EstimateCartStore.money(
                                    price * quantity
                                )
                            )
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                        }
                    } else {
                        Label(
                            "Enter a valid quantity and price.",
                            systemImage: "exclamationmark.circle"
                        )
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                    }
                }
                
                // MARK: - Customer Job
                
                Section("Customer Job") {
                    
                    if let targetAppointmentID {
                        
                        if let appointment = appointments.first(
                            where: { $0.id == targetAppointmentID }
                        ) {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(
                                    "Automatically selected job",
                                    systemImage: "checkmark.circle.fill"
                                )
                                .font(.caption)
                                .foregroundStyle(.green)
                                
                                Text(appointment.customerName)
                                    .font(.headline)
                                
                                Text(appointment.service)
                                    .font(.subheadline)
                                
                                Text(
                                    appointment.date,
                                    format: .dateTime
                                        .month()
                                        .day()
                                        .year()
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                            
                        } else {
                            Label(
                                "The selected job could not be found.",
                                systemImage: "exclamationmark.triangle"
                            )
                            .foregroundStyle(.orange)
                        }
                        
                    } else if appointments.isEmpty {
                        
                        Text(
                            "No jobs available. Create a job in the Calendar first."
                        )
                        .foregroundStyle(.secondary)
                        
                    } else {
                        
                        Picker(
                            "Choose Customer Job",
                            selection: $selectedAppointmentID
                        ) {
                            Text("Select a job")
                                .tag(nil as UUID?)
                            
                            ForEach(appointments) { appointment in
                                Text(
                                    "\(appointment.customerName) — \(appointment.service)"
                                )
                                .tag(Optional(appointment.id))
                            }
                        }
                        .pickerStyle(.navigationLink)
                        
                        if let appointment = selectedAppointment {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(appointment.customerName)
                                    .font(.headline)
                                
                                Text(appointment.service)
                                    .font(.subheadline)
                                
                                Text(
                                    appointment.date,
                                    format: .dateTime
                                        .month()
                                        .day()
                                        .year()
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Add to Estimate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addItem()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canAdd)
                }
                

                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()

                                Button("Done") {
                                    quantityFocused = false
                                }
                            }
                        }
                    }
                    .onAppear {
                        if let targetAppointmentID {
                            selectedAppointmentID = targetAppointmentID
                        }
                    }
                }

                private func addItem() {

                guard let appointment = selectedAppointment,
                      canAdd else {
                    return
                }
                
                let option: String
                
                switch configuration.type {
                case .single:
                    option = "Single Price"
                    
                case .threeTiers:
                    option = selectedTier
                    
                case .measured:
                    option = "Measured Pricing"
                }
                
                let newItem = EstimateCartItem(
                    serviceName: item.title,
                    servicePath: path,
                    pricingOption: option,
                    description: selectedDescription,
                    unitPrice: selectedPrice,
                    quantity: quantityText,
                    unitLabel: unitLabel
                )
                
                EstimateCartStore.add(
                    newItem,
                    to: appointment
                )
                
                dismiss()
            }
        }
