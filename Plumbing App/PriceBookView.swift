import SwiftUI

struct PriceBookView: View {
    
    let targetAppointmentID: UUID?

    init(targetAppointmentID: UUID? = nil) {
        self.targetAppointmentID = targetAppointmentID
    }


    private let items = PriceBookData.rootItems

    @State private var searchText = ""
    @State private var showingCompanySettings = false

    @AppStorage(PriceBookFavoritesStore.storageKey)
    private var favoritesData: Data = Data()

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var favoritePaths: Set<String> {
        let decoded = (try? JSONDecoder().decode(
            [String].self,
            from: favoritesData
        )) ?? []

        return Set(decoded)
    }

    private var favoriteServices: [PriceBookSearchEntry] {
        PriceBookSearch.allServices.filter {
            favoritePaths.contains($0.path)
        }
    }

    private var searchResults: [PriceBookSearchEntry] {
        PriceBookSearch.matching(searchText)
    }

    private var isSearching: Bool {
        !searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Price Book")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Find and manage plumbing services.")
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)

                        TextField(
                            "Search plumbing services...",
                            text: $searchText
                        )
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(12)
                    .background(Color.gray.opacity(0.08))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )

                    if isSearching {
                        searchResultsSection
                    } else {
                        favoritesSection
                        categoriesSection
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Price Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {

                    Button {
                        showingCompanySettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Company Settings")

                    NavigationLink {
                        EstimateCartListView()
                    } label: {
                        Image(systemName: "cart")
                    }
                    .accessibilityLabel("View Estimate Carts")
                }
            }
            .sheet(isPresented: $showingCompanySettings) {
                CompanySettingsView()
            }


        }
    }

    // MARK: - Search Results

    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Search Results")
                .font(.title2)
                .fontWeight(.bold)

            if searchResults.isEmpty {
                ContentUnavailableView(
                    "No Services Found",
                    systemImage: "magnifyingglass",
                    description: Text(
                        "Try searching for a different service."
                    )
                )
            } else {
                ForEach(searchResults) { entry in
                    serviceRow(entry)
                }
            }
        }
    }

    // MARK: - Favorites

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.orange)

                Text("Favorites")
                    .font(.title2)
                    .fontWeight(.bold)
            }

            if favoriteServices.isEmpty {
                Text(
                    "No favorites yet. Open a service and tap the star to add it here."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding()
                .background(Color.gray.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            } else {
                ForEach(favoriteServices) { entry in
                    serviceRow(entry)
                }
            }
        }
    }

    // MARK: - Categories

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 14) {

            Text("Service Categories")
                .font(.title2)
                .fontWeight(.bold)

            LazyVGrid(
                columns: columns,
                spacing: 16
            ) {
                ForEach(items) { item in
                    NavigationLink {
                        PriceBookDetailView(
                            item: item,
                            path: item.title,
                            targetAppointmentID: targetAppointmentID
                        )

                    } label: {
                        PriceBookCard(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Reusable Service Row

    private func serviceRow(
        _ entry: PriceBookSearchEntry
    ) -> some View {
        NavigationLink {
            PriceBookDetailView(
                item: entry.item,
                path: entry.path,
                targetAppointmentID: targetAppointmentID
            )

        } label: {
            HStack(spacing: 12) {

                VStack(alignment: .leading, spacing: 5) {
                    Text(entry.item.title)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(entry.categoryPath)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                if favoritePaths.contains(entry.path) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.orange)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: 48,
                alignment: .leading
            )
            .padding()
            .background(Color.gray.opacity(0.08))
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}


struct PriceBookCard: View {
    let item: PriceBookItem

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            PriceBookCategoryIcon(title: item.title)

            Spacer()

            Text(item.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            Text("\(item.children.count) option\(item.children.count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct PriceBookCategoryIcon: View {
    let title: String

    var body: some View {
        if title == "Water Leak" {
            Image(systemName: "drop.fill")
                .font(.system(size: 30))
                .foregroundStyle(.blue)
                .frame(width: 52, height: 52)
                .background(Color.blue.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14))

        } else if title == "Gas Leak" {
            Image(systemName: "flame.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(.red, .orange)
                .font(.system(size: 30))
                .frame(width: 52, height: 52)
                .background(Color.orange.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14))

        } else if title == "Water Heater" {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.orange.opacity(0.12))
                    .frame(width: 52, height: 62)

                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.orange.opacity(0.8), lineWidth: 2)
                    .frame(width: 52, height: 62)

                VStack(spacing: 5) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(.blue)

                    Image(systemName: "thermometer.medium")
                        .font(.system(size: 14))
                        .foregroundStyle(.orange)
                }

                HStack {
                    Capsule()
                        .fill(Color.orange.opacity(0.8))
                        .frame(width: 8, height: 3)

                    Spacer()

                    Capsule()
                        .fill(Color.orange.opacity(0.8))
                        .frame(width: 8, height: 3)
                }
                .frame(width: 64)
            }

        } else {
            Image(systemName: "square.grid.2x2.fill")
                .font(.system(size: 28))
                .foregroundStyle(.blue)
                .frame(width: 52, height: 52)
                .background(Color.blue.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

struct PriceBookDetailView: View {
    let item: PriceBookItem
    let path: String
    let targetAppointmentID: UUID?

    var body: some View {
        Group {
            if item.isLeaf {
                PriceBookLeafView(
                    item: item,
                    path: path,
                    targetAppointmentID: targetAppointmentID
                )

            } else {
                List {
                    Section {
                        ForEach(item.children) { child in
                            NavigationLink {
                                PriceBookDetailView(
                                    item: child,
                                    path: "\(path) / \(child.title)",
                                    targetAppointmentID: targetAppointmentID
                                )

                            } label: {
                                HStack(spacing: 12) {
                                    if let icon = child.icon {
                                        Image(systemName: icon)
                                            .foregroundStyle(.blue)
                                    } else {
                                        Image(systemName: "chevron.right.circle.fill")
                                            .foregroundStyle(.blue.opacity(0.8))
                                    }

                                    Text(child.title)

                                    Spacer()

                                    if !child.isLeaf {
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    } header: {
                        Text(item.title)
                    }
                }
                .navigationTitle(item.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink {
                            EstimateCartListView()
                        } label: {
                            Image(systemName: "cart")
                        }
                        .accessibilityLabel("View Estimate Carts")
                    }
                }

            }
        }
    }
}


struct PriceBookLeafView: View {

    let item: PriceBookItem
    let path: String
    let targetAppointmentID: UUID?

    @AppStorage(PriceBookPricingStore.storageKey)
    private var pricingData: Data = Data()

    @AppStorage(PriceBookDescriptionStore.storageKey)
    private var descriptionsData: Data = Data()

    @AppStorage(PriceBookConfigurationStore.storageKey)
    private var configurationsData: Data = Data()
    
    @AppStorage(PriceBookFavoritesStore.storageKey)
    private var favoritesData: Data = Data()

    private var isFavorite: Bool {
        let saved = (try? JSONDecoder().decode(
            [String].self,
            from: favoritesData
        )) ?? []

        return saved.contains(path)
    }


    @State private var showingPriceEditor = false
    @State private var showingDescriptionEditor = false
    @State private var showingConfigurationEditor = false
    @State private var showingAddToEstimate = false

    @State private var quantityText = ""
    @FocusState private var isQuantityFocused: Bool

    private var prices: ServicePrices {
        let saved = (try? JSONDecoder().decode(
            [String: ServicePrices].self,
            from: pricingData
        )) ?? [:]

        return saved[path] ?? ServicePrices()
    }

    private var descriptions: ServiceDescriptions {
        let saved = (try? JSONDecoder().decode(
            [String: ServiceDescriptions].self,
            from: descriptionsData
        )) ?? [:]

        return saved[path] ?? ServiceDescriptions()
    }

    private var configuration: ServicePricingConfiguration {
        let saved = (try? JSONDecoder().decode(
            [String: ServicePricingConfiguration].self,
            from: configurationsData
        )) ?? [:]

        return saved[path] ?? ServicePricingConfiguration()
    }

    private var calculatedAmount: String {
        guard
            PriceBookPricingStore.isValidPrice(quantityText),
            PriceBookPricingStore.isValidPrice(configuration.rate),
            let quantity = Decimal(
                string: quantityText,
                locale: Locale(identifier: "en_US_POSIX")
            ),
            let rate = Decimal(
                string: configuration.rate,
                locale: Locale(identifier: "en_US_POSIX")
            ),
            quantity > 0,
            rate >= 0
        else {
            return "Enter a valid quantity and rate"
        }

        return PriceBookPricingStore.formatted(
            NSDecimalNumber(decimal: quantity * rate).stringValue
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Image placeholder
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.gray.opacity(0.12))
                    .frame(height: 120)
                    .overlay {
                        VStack(spacing: 12) {
                            Image(systemName: "photo")
                                .font(.system(size: 36))
                                .foregroundStyle(.secondary)

                            Text("Service Image Placeholder")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.title)
                        .fontWeight(.bold)

                    Text(path)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    showingAddToEstimate = true
                } label: {
                    Label(
                        "Add to Estimate",
                        systemImage: "cart.badge.plus"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)


                // Service description
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Service Description")
                            .font(.headline)

                        Spacer()

                        Button {
                            showingDescriptionEditor = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                    }

                    Text(
                        descriptions.overview.isEmpty
                            ? "No service description added yet."
                            : descriptions.overview
                    )
                    .foregroundStyle(.secondary)
                }

                Divider()

                // Pricing type settings
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Pricing")
                            .font(.title2)
                            .fontWeight(.bold)

                        Spacer()

                        Button {
                            showingConfigurationEditor = true
                        } label: {
                            Label("Settings", systemImage: "gearshape")
                        }
                    }

                    Label(
                        configuration.type.rawValue,
                        systemImage: "tag.fill"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    switch configuration.type {

                    case .single:
                        PriceOptionCard(
                            title: "Service Price",
                            subtitle: "Fixed price for this service",
                            priceText: PriceBookPricingStore.formatted(
                                configuration.singlePrice
                            )
                        )

                    case .threeTiers:
                        threeTierPricing

                    case .measured:
                        measuredPricing
                    }
                }
            }
            .padding()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isQuantityFocused = false
        }

        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 14) {

                        // Favorites Star
                        Button {
                            PriceBookFavoritesStore.toggle(path)
                        } label: {
                            Image(systemName: isFavorite ? "star.fill" : "star")
                                .foregroundStyle(isFavorite ? Color.orange : Color.gray)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            isFavorite
                                ? "Remove from Favorites"
                                : "Add to Favorites"
                        )

                        // Shopping Cart
                        NavigationLink {
                            EstimateCartListView()
                        } label: {
                            Image(systemName: "cart")
                                .foregroundStyle(Color.blue)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("View Estimate Carts")

                    }

                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        isQuantityFocused = false
                    }
                }
            }

        .sheet(isPresented: $showingPriceEditor) {
            PriceEditorView(prices: prices) { updated in
                PriceBookPricingStore.save(updated, for: path)
            }
        }

        .sheet(isPresented: $showingDescriptionEditor) {
            ServiceDescriptionEditorView(
                descriptions: descriptions
            ) { updated in
                PriceBookDescriptionStore.save(
                    updated,
                    for: path
                )
            }
        }

        .sheet(isPresented: $showingConfigurationEditor) {
            PricingConfigurationEditorView(
                configuration: configuration
            ) { updated in
                PriceBookConfigurationStore.save(
                    updated,
                    for: path
                )
            }
        }
        
        .sheet(isPresented: $showingAddToEstimate) {
            AddServiceToEstimateView(
                item: item,
                path: path,
                prices: prices,
                descriptions: descriptions,
                configuration: configuration,
                targetAppointmentID: targetAppointmentID
            )
        }


    }

    private var threeTierPricing: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Text("Pricing Options")
                    .font(.headline)

                Spacer()

                Button {
                    showingPriceEditor = true
                } label: {
                    Label("Edit Prices", systemImage: "pencil")
                }
            }

            PriceOptionCard(
                title: "Basic",
                subtitle: descriptions.basic.isEmpty
                    ? "No details added yet"
                    : descriptions.basic,
                priceText: PriceBookPricingStore.formatted(
                    prices.basic
                )
            )

            PriceOptionCard(
                title: "Standard",
                subtitle: descriptions.standard.isEmpty
                    ? "No details added yet"
                    : descriptions.standard,
                priceText: PriceBookPricingStore.formatted(
                    prices.standard
                ),
                isHighlighted: true
            )

            PriceOptionCard(
                title: "Premium",
                subtitle: descriptions.premium.isEmpty
                    ? "No details added yet"
                    : descriptions.premium,
                priceText: PriceBookPricingStore.formatted(
                    prices.premium
                )
            )
        }
    }

    private var measuredPricing: some View {
        VStack(alignment: .leading, spacing: 14) {

            VStack(alignment: .leading, spacing: 6) {
                Text("Rate per \(configuration.unit.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(
                    PriceBookPricingStore.formatted(
                        configuration.rate
                    )
                )
                .font(.title2)
                .fontWeight(.semibold)
            }

            Divider()

            TextField(
                "Enter quantity",
                text: $quantityText
            )
            .keyboardType(.decimalPad)
            .textFieldStyle(.roundedBorder)
            .focused($isQuantityFocused)
            .submitLabel(.done)


            Text("Quantity in \(configuration.unit.rawValue.lowercased())")
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                Text("Calculated Amount")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(calculatedAmount)
                    .font(.title2)
                    .fontWeight(.bold)
            }

            Text(
                "Preliminary calculation only. Final pricing may depend on site conditions, materials, labor, and other requirements."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}


struct PriceOptionCard: View {
    let title: String
    let subtitle: String
    let priceText: String
    var isHighlighted: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.headline)

                if isHighlighted {
                    Text("Recommended")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.12))
                        .foregroundStyle(.blue)
                        .clipShape(Capsule())
                }

                Spacer()
            }

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(priceText)
                .font(.title3)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            isHighlighted
                ? Color.blue.opacity(0.08)
                : Color.gray.opacity(0.08)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    PriceBookView()
}
