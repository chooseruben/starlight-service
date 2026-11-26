
import SwiftUI

struct CustomerDetailView: View {

    let onSave: (PlumbingCustomer) -> Void

    @State private var currentCustomer: PlumbingCustomer
    @State private var showingEditCustomer = false

    @AppStorage("savedPlumbingAppointments")
    private var appointmentsData: Data = Data()

    init(
        customer: PlumbingCustomer,
        onSave: @escaping (PlumbingCustomer) -> Void
    ) {
        _currentCustomer = State(initialValue: customer)
        self.onSave = onSave
    }

    private var customerJobs: [PlumbingAppointment] {
        let all = (try? JSONDecoder().decode(
            [PlumbingAppointment].self,
            from: appointmentsData
        )) ?? []

        return all
            .filter { $0.customerID == currentCustomer.id }
            .sorted { $0.date > $1.date }
    }

    private var completedJobs: Int {
        customerJobs.filter {
            $0.status == "Completed"
        }.count
    }

    private var initials: String {
        currentCustomer.name
            .split(separator: " ")
            .prefix(2)
            .map { String($0.prefix(1)).uppercased() }
            .joined()
    }

    private var phone: String {
        PhoneNumberFormatter.dialable(currentCustomer.phone)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                
                // MARK: - Contact Header
                
                VStack(spacing: 10) {
                    Text(initials)
                        .font(.largeTitle)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(width: 90, height: 90)
                        .background(Color.gray)
                        .clipShape(Circle())
                    
                    Text(currentCustomer.name)
                        .font(.title)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    if !currentCustomer.phone.isEmpty {
                        Text(
                            PhoneNumberFormatter.format(
                                currentCustomer.phone
                            )
                        )
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 12)
                
                // MARK: - Quick Contact Actions
                
                HStack(spacing: 12) {
                    
                    if !phone.isEmpty {
                        if let smsURL = URL(
                            string: "sms:\(phone)"
                        ) {
                            Link(destination: smsURL) {
                                contactAction(
                                    title: "Message",
                                    icon: "message.fill"
                                )
                            }
                        }
                        
                        if let callURL = URL(
                            string: "tel:\(phone)"
                        ) {
                            Link(destination: callURL) {
                                contactAction(
                                    title: "Call",
                                    icon: "phone.fill"
                                )
                            }
                        }
                    }
                    
                    if !currentCustomer.email.isEmpty {
                        if let encoded = currentCustomer.email
                            .addingPercentEncoding(
                                withAllowedCharacters: .urlPathAllowed
                            ),
                           let emailURL = URL(
                            string: "mailto:\(encoded)"
                           ) {
                            Link(destination: emailURL) {
                                contactAction(
                                    title: "Email",
                                    icon: "envelope.fill"
                                )
                            }
                        }
                    }
                }
                
                // MARK: - Contact Information
                
                VStack(alignment: .leading, spacing: 16) {
                    
                    if !currentCustomer.phone.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("mobile")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            if let url = URL(
                                string: "tel:\(phone)"
                            ) {
                                Link(
                                    PhoneNumberFormatter.format(
                                        currentCustomer.phone
                                    ),
                                    destination: url
                                )
                            }
                        }
                    }
                    
                    if !currentCustomer.email.isEmpty {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("email")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            Text(currentCustomer.email)
                                .foregroundStyle(.blue)
                        }
                    }
                    
                    if !currentCustomer.address.isEmpty {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Service Address")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            AppointmentMapView(
                                address: currentCustomer.address
                            )
                        }
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding()
                .background(Color.gray.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
                
                // MARK: - Service Overview
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Service Overview")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 12) {
                        overviewCard(
                            title: "Total Jobs",
                            count: customerJobs.count,
                            icon: "wrench.fill"
                        )
                        
                        overviewCard(
                            title: "Completed",
                            count: completedJobs,
                            icon: "checkmark.circle.fill"
                        )
                    }
                }
                
                // MARK: - Service History
                
                VStack(alignment: .leading, spacing: 14) {
                    Text("Service History")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if customerJobs.isEmpty {
                        ContentUnavailableView(
                            "No Linked Jobs",
                            systemImage: "clock.arrow.circlepath",
                            description: Text(
                                "This customer's jobs will appear here."
                            )
                        )
                    } else {
                        ForEach(customerJobs) { job in
                            VStack(alignment: .leading, spacing: 0) {

                                NavigationLink {
                                    AppointmentDetailView(appointment: job)
                                } label: {
                                    HStack(spacing: 12) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(job.service)
                                                .font(.headline)

                                            Text(
                                                job.date,
                                                format: .dateTime
                                                    .month()
                                                    .day()
                                                    .year()
                                            )
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 65)
                                    .padding(16)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                Divider()
                                    .padding(.horizontal, 16)

                                HStack {
                                    JobStatusMenu(appointmentID: job.id)

                                    Spacer()
                                }
                                .padding(12)
                            }
                            .background(Color.gray.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                    }
                }
                    
                    // MARK: - Customer Notes
                    
                    if !currentCustomer.notes.isEmpty {
                        VStack(
                            alignment: .leading,
                            spacing: 10
                        ) {
                            Text("Customer Notes")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(currentCustomer.notes)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )
                                .padding()
                                .background(Color.gray.opacity(0.08))
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 14)
                                )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Customer Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingEditCustomer = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                }
            }
            .sheet(isPresented: $showingEditCustomer) {
                CustomerFormView(
                    customer: currentCustomer
                ) { updated in
                    currentCustomer = updated
                    onSave(updated)
                }
            }
        }
        
        // MARK: - Contact Button Design
        
        private func contactAction(
            title: String,
            icon: String
        ) -> some View {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundStyle(.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.blue.opacity(0.09))
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
        
        // MARK: - Overview Card
        
        private func overviewCard(
            title: String,
            count: Int,
            icon: String
        ) -> some View {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(.blue)
                
                Text("\(count)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
            .background(Color.gray.opacity(0.08))
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
        }
    }
