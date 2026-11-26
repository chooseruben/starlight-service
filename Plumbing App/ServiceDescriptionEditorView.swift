
import SwiftUI

struct ServiceDescriptionEditorView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var draft: ServiceDescriptions

    let onSave: (ServiceDescriptions) -> Void

    init(
        descriptions: ServiceDescriptions,
        onSave: @escaping (ServiceDescriptions) -> Void
    ) {
        _draft = State(initialValue: descriptions)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {

                Section {
                    TextField(
                        "Describe the plumbing service...",
                        text: $draft.overview,
                        axis: .vertical
                    )
                    .lineLimit(3...8)
                } header: {
                    Text("Service Overview")
                } footer: {
                    Text(
                        "Explain what the service involves."
                    )
                }

                Section("Basic Option") {
                    TextField(
                        "What's included in Basic?",
                        text: $draft.basic,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                Section("Standard Option") {
                    TextField(
                        "What's included in Standard?",
                        text: $draft.standard,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                Section("Premium Option") {
                    TextField(
                        "What's included in Premium?",
                        text: $draft.premium,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Service Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(draft)
                        dismiss()
                    }
                }
            }
        }
    }
}
