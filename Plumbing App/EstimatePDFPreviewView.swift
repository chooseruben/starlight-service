
import SwiftUI
import PDFKit

struct EstimatePDFDocument: Identifiable {
    let id = UUID()
    let url: URL
}

struct EstimatePDFPreviewView: View {

    @Environment(\.dismiss) private var dismiss

    let url: URL

    var body: some View {
        NavigationStack {
            PDFDocumentViewer(url: url)
                .navigationTitle("Estimate Preview")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Close") {
                            dismiss()
                        }
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: url) {
                            Label(
                                "Share",
                                systemImage: "square.and.arrow.up"
                            )
                        }
                    }
                }
        }
    }
}

struct PDFDocumentViewer: UIViewRepresentable {

    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.backgroundColor = .systemGroupedBackground

        return view
    }

    func updateUIView(
        _ uiView: PDFView,
        context: Context
    ) {
        if uiView.document?.documentURL != url {
            uiView.document = PDFDocument(url: url)
        }
    }
}
