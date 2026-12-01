
import Foundation

struct EstimateCartItem: Identifiable, Codable, Equatable {
    var id = UUID()

    var serviceName: String
    var servicePath: String
    var pricingOption: String
    var description: String

    // Snapshots of the selected price and quantity
    var unitPrice: String
    var quantity: String
    var unitLabel: String

    var lineTotal: Decimal {
        let price = Decimal(
            string: unitPrice,
            locale: Locale(identifier: "en_US_POSIX")
        ) ?? 0

        let amount = Decimal(
            string: quantity,
            locale: Locale(identifier: "en_US_POSIX")
        ) ?? 0

        return price * amount
    }
}

struct EstimateCartDraft: Identifiable, Codable {
    var appointmentID: UUID
    var customerID: UUID?

    var customerName: String
    var jobName: String
    var jobDate: Date

    var items: [EstimateCartItem] = []

    var id: UUID { appointmentID }

    var subtotal: Decimal {
        items.reduce(Decimal.zero) {
            $0 + $1.lineTotal
        }
    }
}

enum EstimateCartStore {

    static let storageKey = "starLightEstimateCartsV1"

    static func load() -> [String: EstimateCartDraft] {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (try? JSONDecoder().decode(
            [String: EstimateCartDraft].self,
            from: data
        )) ?? [:]
    }

    static func saveAll(
        _ carts: [String: EstimateCartDraft]
    ) {
        guard let data = try? JSONEncoder().encode(
            carts
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }

    static func add(
        _ item: EstimateCartItem,
        to appointment: PlumbingAppointment
    ) {
        var carts = load()
        let key = appointment.id.uuidString

        var draft = carts[key] ?? EstimateCartDraft(
            appointmentID: appointment.id,
            customerID: appointment.customerID,
            customerName: appointment.customerName,
            jobName: appointment.service,
            jobDate: appointment.date
        )

        draft.items.append(item)
        carts[key] = draft

        saveAll(carts)
    }

    static func removeItem(
        _ itemID: UUID,
        from appointmentID: UUID
    ) {
        var carts = load()
        let key = appointmentID.uuidString

        guard var draft = carts[key] else {
            return
        }

        draft.items.removeAll {
            $0.id == itemID
        }

        if draft.items.isEmpty {
            carts.removeValue(forKey: key)
        } else {
            carts[key] = draft
        }

        saveAll(carts)
    }
    
    static func updateItem(
        _ updatedItem: EstimateCartItem,
        in appointmentID: UUID
    ) {
        var carts = load()
        let key = appointmentID.uuidString

        guard var draft = carts[key],
              let index = draft.items.firstIndex(
                  where: { $0.id == updatedItem.id }
              ) else {
            return
        }

        draft.items[index] = updatedItem
        carts[key] = draft

        saveAll(carts)
    }

    static func addCustomItem(
        _ item: EstimateCartItem,
        to appointmentID: UUID
    ) {
        var carts = load()
        let key = appointmentID.uuidString

        guard var draft = carts[key] else {
            return
        }

        draft.items.append(item)
        carts[key] = draft

        saveAll(carts)
    }
    
    static func clearCart(
        for appointmentID: UUID
    ) {
        var carts = load()

        carts.removeValue(
            forKey: appointmentID.uuidString
        )

        saveAll(carts)
    }
    
    static func money(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")

        return formatter.string(
            from: NSDecimalNumber(decimal: value)
        ) ?? "$0.00"
    }
}
