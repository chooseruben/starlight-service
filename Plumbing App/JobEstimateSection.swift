
import SwiftUI

struct JobEstimateSection: View {

    let appointment: PlumbingAppointment
    @State private var showingPriceBook = false

    @AppStorage(EstimateCartStore.storageKey)
    private var cartsData: Data = Data()

    private var cart: EstimateCartDraft? {
        let saved = (try? JSONDecoder().decode(
            [String: EstimateCartDraft].self,
            from: cartsData
        )) ?? [:]

        return saved[appointment.id.uuidString]
    }

    private var itemCount: Int {
        cart?.items.count ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // MARK: - Section Title

            HStack(spacing: 10) {
                Image(systemName: "doc.text")
                    .foregroundStyle(.blue)

                Text("Job Estimate")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                if cart != nil {
                    Text("Draft")
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.orange.opacity(0.12))
                        .foregroundStyle(.orange)
                        .clipShape(Capsule())
                }
            }

            // MARK: - Estimate Information

            if let cart = cart {
                VStack(alignment: .leading, spacing: 12) {

                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(
                                "\(itemCount) item\(itemCount == 1 ? "" : "s")"
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                            Text(
                                EstimateCartStore.money(
                                    cart.subtotal
                                )
                            )
                            .font(.title)
                            .fontWeight(.bold)
                        }

                        Spacer()

                        Image(systemName: "cart.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }

                    NavigationLink {
                        EstimateCartDetailView(
                            appointmentID: appointment.id
                        )
                    } label: {
                        Label(
                            "View Estimate Cart",
                            systemImage: "arrow.right"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )

            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Label(
                        "No estimate created yet",
                        systemImage: "cart"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    Text(
                        "Add services from the Price Book to start an estimate for this job."
                    )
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
                    RoundedRectangle(cornerRadius: 16)
                )
            }
            
            // MARK: - Add Services to This Job

            Button {
                showingPriceBook = true
            } label: {
                Label(
                    "Add Services from Price Book",
                    systemImage: "plus.circle.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)

        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        
        .sheet(isPresented: $showingPriceBook) {
            PriceBookView(
                targetAppointmentID: appointment.id
            )
        }

    }
}
