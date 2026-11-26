
import Foundation

// Represents one service and its full navigation path.
struct PriceBookSearchEntry: Identifiable {
    let item: PriceBookItem
    let path: String

    var id: String { path }

    var categoryPath: String {
        let parts = path.components(separatedBy: " / ")
        return parts.dropLast().joined(separator: " / ")
    }
}

// Finds all final services in the nested Price Book.
enum PriceBookSearch {

    static var allServices: [PriceBookSearchEntry] {
        flatten(
            PriceBookData.rootItems,
            parentPath: ""
        )
    }

    private static func flatten(
        _ items: [PriceBookItem],
        parentPath: String
    ) -> [PriceBookSearchEntry] {

        var results: [PriceBookSearchEntry] = []

        for item in items {
            let path = parentPath.isEmpty
                ? item.title
                : "\(parentPath) / \(item.title)"

            if item.isLeaf {
                results.append(
                    PriceBookSearchEntry(
                        item: item,
                        path: path
                    )
                )
            } else {
                results.append(
                    contentsOf: flatten(
                        item.children,
                        parentPath: path
                    )
                )
            }
        }

        return results
    }

    static func matching(
        _ query: String
    ) -> [PriceBookSearchEntry] {
        let term = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !term.isEmpty else {
            return []
        }

        return allServices.filter {
            $0.path.localizedCaseInsensitiveContains(term)
        }
    }
}

// Favorites are stored separately from prices.
enum PriceBookFavoritesStore {

    static let storageKey = "starLightPriceBookFavoritesV1"

    static func load() -> Set<String> {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ),
        let saved = try? JSONDecoder().decode(
            [String].self,
            from: data
        ) else {
            return []
        }

        return Set(saved)
    }

    static func save(_ favorites: Set<String>) {
        guard let data = try? JSONEncoder().encode(
            Array(favorites).sorted()
        ) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }

    static func toggle(_ path: String) {
        var favorites = load()

        if favorites.contains(path) {
            favorites.remove(path)
        } else {
            favorites.insert(path)
        }

        save(favorites)
    }
}
