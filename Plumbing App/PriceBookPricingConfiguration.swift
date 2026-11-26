
import Foundation

enum ServicePricingType: String, Codable, CaseIterable, Identifiable {
    case single = "Single Price"
    case threeTiers = "Three Pricing Options"
    case measured = "Measured Pricing"

    var id: String { rawValue }
}

enum MeasurementUnit: String, Codable, CaseIterable, Identifiable {
    case linearFoot = "Linear Foot"
    case squareFoot = "Square Foot"

    var id: String { rawValue }
}

struct ServicePricingConfiguration: Codable, Equatable {
    var type: ServicePricingType = .threeTiers

    // Single price
    var singlePrice: String = ""

    // Measured pricing
    var rate: String = ""
    var unit: MeasurementUnit = .linearFoot
}

enum PriceBookConfigurationStore {

    static let storageKey = "starLightPricingConfigurationsV1"

    static func load() -> [String: ServicePricingConfiguration] {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (try? JSONDecoder().decode(
            [String: ServicePricingConfiguration].self,
            from: data
        )) ?? [:]
    }

    static func save(
        _ configuration: ServicePricingConfiguration,
        for path: String
    ) {
        var all = load()
        all[path] = configuration

        guard let data = try? JSONEncoder().encode(all) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
