
import Foundation

struct CompanyProfile: Codable, Equatable {
    var name: String = "StarLight Plumbing"
    var phone: String = ""
    var email: String = ""
    var address: String = ""
    var website: String = ""
    var licenseNumber: String = ""
    var logoData: Data? = nil
}

enum CompanyProfileStore {

    static let storageKey = "starLightCompanyProfileV1"

    static func load() -> CompanyProfile {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return CompanyProfile()
        }

        return (try? JSONDecoder().decode(
            CompanyProfile.self,
            from: data
        )) ?? CompanyProfile()
    }

    static func save(_ profile: CompanyProfile) {
        guard let data = try? JSONEncoder().encode(
            profile
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }
}
