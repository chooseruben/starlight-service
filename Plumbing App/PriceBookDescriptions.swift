
import Foundation

struct ServiceDescriptions: Codable, Equatable {
    var overview: String = ""
    var basic: String = ""
    var standard: String = ""
    var premium: String = ""
}

enum PriceBookDescriptionStore {

    static let storageKey = "starLightServiceDescriptionsV1"

    static func load() -> [String: ServiceDescriptions] {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return [:]
        }

        return (try? JSONDecoder().decode(
            [String: ServiceDescriptions].self,
            from: data
        )) ?? [:]
    }

    static func save(
        _ descriptions: ServiceDescriptions,
        for servicePath: String
    ) {
        var allDescriptions = load()
        allDescriptions[servicePath] = descriptions

        guard let data = try? JSONEncoder().encode(
            allDescriptions
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
