
import SwiftUI
import PhotosUI
import UIKit

struct CompanySettingsView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var profile = CompanyProfileStore.load()
    @State private var selectedLogo: PhotosPickerItem?
    @State private var isLoadingLogo = false
    @State private var logoError = false

    @FocusState private var isEditingField: Bool

    private var logoImage: UIImage? {
        if let data = profile.logoData,
           let image = UIImage(data: data) {
            return image
        }

        return UIImage(named: "StarlightLogo")
    }


    private var canSave: Bool {
        !profile.name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {

                // MARK: - Company Logo

                Section("Company Logo") {
                    VStack(spacing: 16) {

                        Group {
                            if let logoImage {
                                Image(uiImage: logoImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 260)
                                    .frame(height: 150)
                            } else {
                                Image("StarlightLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 260)
                                    .frame(height: 150)
                            }

                        }
                        .frame(maxWidth: .infinity)

                        PhotosPicker(
                            selection: $selectedLogo,
                            matching: .images
                        ) {
                            Label(
                                logoImage == nil
                                    ? "Choose Company Logo"
                                    : "Change Company Logo",
                                systemImage: "photo.on.rectangle"
                            )

                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        if isLoadingLogo {
                            ProgressView("Loading logo...")
                        }

                        if profile.logoData != nil {
                            Button("Remove Logo", role: .destructive) {
                                profile.logoData = nil
                                selectedLogo = nil
                            }
                        }
                    }
                    .padding(.vertical, 10)
                }

                // MARK: - Business Information

                Section("Business Information") {
                    TextField(
                        "Company Name",
                        text: $profile.name
                    )
                    .textInputAutocapitalization(.words)
                    .focused($isEditingField)

                    TextField(
                        "Business Phone",
                        text: Binding(
                            get: {
                                profile.phone
                            },
                            set: { newValue in
                                let digits = String(
                                    newValue.filter(\.isNumber).prefix(10)
                                )

                                switch digits.count {
                                case 0...3:
                                    profile.phone = digits

                                case 4...6:
                                    profile.phone =
                                        "(\(digits.prefix(3))) \(digits.dropFirst(3))"

                                default:
                                    let area = digits.prefix(3)
                                    let middle = digits.dropFirst(3).prefix(3)
                                    let last = digits.dropFirst(6)

                                    profile.phone = "(\(area)) \(middle)-\(last)"
                                }
                            }
                        )
                    )
                    .keyboardType(.phonePad)
                    .focused($isEditingField)


                    TextField(
                        "Business Email",
                        text: $profile.email
                    )
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isEditingField)

                    TextField(
                        "Business Address",
                        text: $profile.address,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .focused($isEditingField)
                }

                // MARK: - Additional Details

                Section {
                    TextField(
                        "Website (optional)",
                        text: $profile.website
                    )
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isEditingField)

                    TextField(
                        "License Number (optional)",
                        text: $profile.licenseNumber
                    )
                    .focused($isEditingField)
                } header: {
                    Text("Additional Details")
                } footer: {
                    Text(
                        "Enter your company's actual licensing information if applicable. These details can be included in future estimate documents."
                    )
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Company Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        CompanyProfileStore.save(profile)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave || isLoadingLogo)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        isEditingField = false
                    }
                }
            }
            .onChange(of: selectedLogo) { _, newValue in
                guard let newValue else { return }

                Task {
                    await loadLogo(from: newValue)
                }
            }
            .alert(
                "Couldn't Load Logo",
                isPresented: $logoError
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please select a different image.")
            }
        }
    }

    @MainActor
    private func loadLogo(
        from item: PhotosPickerItem
    ) async {
        isLoadingLogo = true
        defer { isLoadingLogo = false }

        do {
            guard let data = try await item.loadTransferable(
                type: Data.self
            ),
            let image = UIImage(data: data) else {
                logoError = true
                return
            }

            // Resize the logo to avoid saving a huge photo.
            let maxSide: CGFloat = 700
            let scale = min(
                1,
                maxSide / max(image.size.width, image.size.height)
            )

            let targetSize = CGSize(
                width: max(1, image.size.width * scale),
                height: max(1, image.size.height * scale)
            )

            let renderer = UIGraphicsImageRenderer(
                size: targetSize
            )

            let resizedImage = renderer.image { _ in
                image.draw(
                    in: CGRect(
                        origin: .zero,
                        size: targetSize
                    )
                )
            }

            guard let compressed = resizedImage.jpegData(
                compressionQuality: 0.65
            ) else {
                logoError = true
                return
            }

            profile.logoData = compressed

        } catch {
            logoError = true
        }
    }
}
