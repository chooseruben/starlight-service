
import Foundation

struct ServicePrices: Codable, Equatable {
    var basic: String = ""
    var standard: String = ""
    var premium: String = ""
}

enum PriceBookPricingStore {

    static let storageKey = "starLightServicePricesV1"

    static func load() -> [String: ServicePrices] {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (try? JSONDecoder().decode(
            [String: ServicePrices].self,
            from: data
        )) ?? [:]
    }

    static func save(
        _ prices: ServicePrices,
        for servicePath: String
    ) {
        var allPrices = load()
        allPrices[servicePath] = prices

        guard let data = try? JSONEncoder().encode(
            allPrices
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }

    static func formatted(_ value: String) -> String {
        guard !value.isEmpty,
              let amount = Decimal(
                  string: value,
                  locale: Locale(identifier: "en_US_POSIX")
              )
        else {
            return "Not set"
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")

        return formatter.string(
            from: NSDecimalNumber(decimal: amount)
        ) ?? "Not set"
    }

    static func isValidPrice(_ value: String) -> Bool {
        value.isEmpty ||
        value.range(
            of: #"^\d+(\.\d{1,2})?$"#,
            options: .regularExpression
        ) != nil
    }
}
