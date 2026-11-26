import Foundation

struct PriceBookItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let icon: String?
    let imageName: String?
    let children: [PriceBookItem]

    init(
        title: String,
        icon: String? = nil,
        imageName: String? = nil,
        children: [PriceBookItem] = []
    ) {
        self.title = title
        self.icon = icon
        self.imageName = imageName
        self.children = children
    }

    var isLeaf: Bool {
        children.isEmpty
    }
}

enum PriceBookData {

    static let rootItems: [PriceBookItem] = [
        PriceBookItem(
            title: "Water Leak",
            icon: "drop.fill",
            imageName: "waterLeak",
            children: [
                PriceBookItem(
                    title: "Interior",
                    children: [
                        PriceBookItem(title: "Copper Line"),
                        PriceBookItem(title: "CPVC"),
                        PriceBookItem(title: "PVC"),
                        PriceBookItem(title: "PEX Pipe")
                    ]
                ),
                PriceBookItem(
                    title: "Exterior",
                    children: [
                        PriceBookItem(title: "Copper Line"),
                        PriceBookItem(title: "CPVC"),
                        PriceBookItem(title: "PVC"),
                        PriceBookItem(title: "PEX Pipe")
                    ]
                )
            ]
        ),

        PriceBookItem(
            title: "Gas Leak",
            icon: "flame.fill",
            imageName: "gasLeak",
            children: [
                PriceBookItem(
                    title: "Interior",
                    children: [
                        PriceBookItem(
                            title: "Square Footage Pricing",
                            children: [
                                PriceBookItem(title: "1/2 in"),
                                PriceBookItem(title: "3/4 in"),
                                PriceBookItem(title: "1 in")
                            ]
                        )
                    ]
                ),
                PriceBookItem(
                    title: "Exterior",
                    children: [
                        PriceBookItem(
                            title: "Square Footage Pricing",
                            children: [
                                PriceBookItem(title: "1/2 in"),
                                PriceBookItem(title: "3/4 in"),
                                PriceBookItem(title: "1 in"),
                                PriceBookItem(title: "1 3/4 in")
                            ]
                        )
                    ]
                )
            ]
        ),

        PriceBookItem(
            title: "Water Heater",
            icon: "drop.circle.fill",
            imageName: "waterHeater",
            children: [
                PriceBookItem(title: "Water Heater Maintenance Flush"),
                PriceBookItem(
                    title: "Water Heater Pan Replacement",
                    children: [
                        PriceBookItem(title: "Change Out the Pan"),
                        PriceBookItem(title: "Pan and Pan Drain Line")
                    ]
                ),
                PriceBookItem(title: "Vent Line Replacement"),
                PriceBookItem(title: "TMP Line Replacement"),
                PriceBookItem(title: "Ball Valve Replacement"),
                PriceBookItem(title: "Water Supply Lines"),
                PriceBookItem(title: "Gas Supply Line"),

                PriceBookItem(
                    title: "Electric",
                    children: [
                        PriceBookItem(
                            title: "Customer Providing the Tank",
                            children: [
                                PriceBookItem(title: "40 gal"),
                                PriceBookItem(title: "50 gal")
                            ]
                        ),
                        PriceBookItem(
                            title: "Starlight Providing the Tank",
                            children: [
                                PriceBookItem(title: "40 gal"),
                                PriceBookItem(title: "50 gal")
                            ]
                        )
                    ]
                ),

                PriceBookItem(
                    title: "Natural Gas",
                    children: [
                        PriceBookItem(
                            title: "Customer Providing the Tank",
                            children: [
                                PriceBookItem(title: "40 gal"),
                                PriceBookItem(title: "50 gal")
                            ]
                        ),
                        PriceBookItem(
                            title: "Starlight Providing the Tank",
                            children: [
                                PriceBookItem(title: "40 gal"),
                                PriceBookItem(title: "50 gal")
                            ]
                        )
                    ]
                )
            ]
        )
    ]
}
