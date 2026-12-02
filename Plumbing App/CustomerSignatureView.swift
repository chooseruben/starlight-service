
import SwiftUI
import UIKit

// MARK: - Signature Stroke

private struct SignatureStroke {
    var points: [CGPoint] = []
}

// MARK: - Customer Signature View

struct CustomerSignatureView: View {

    @Environment(\.dismiss) private var dismiss

    let customerName: String
    let onSave: (Data) -> Void

    @State private var strokes: [SignatureStroke] = []
    @State private var currentStroke = SignatureStroke()
    @State private var canvasWidth: CGFloat = 1

    private var hasSignature: Bool {
        !strokes.isEmpty || !currentStroke.points.isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                VStack(alignment: .leading, spacing: 8) {

                    Text("Customer Signature")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Customer: \(customerName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(
                        "Please review the estimate before signing."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // MARK: - Signature Canvas

                GeometryReader { geometry in

                    Canvas { context, size in

                        for stroke in strokes {
                            draw(
                                stroke,
                                in: context
                            )
                        }

                        draw(
                            currentStroke,
                            in: context
                        )
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in

                                let point = CGPoint(
                                    x: min(
                                        max(value.location.x, 0),
                                        geometry.size.width
                                    ),
                                    y: min(
                                        max(value.location.y, 0),
                                        geometry.size.height
                                    )
                                )

                                currentStroke.points.append(point)
                            }
                            .onEnded { _ in

                                if !currentStroke.points.isEmpty {
                                    strokes.append(currentStroke)
                                }

                                currentStroke = SignatureStroke()
                            }
                    )
                        
                    .onAppear {
                        canvasWidth = geometry.size.width
                    }
                    .onChange(of: geometry.size.width) { _, newWidth in
                        canvasWidth = newWidth
                    }
                }
                .frame(height: 230)
                .background(Color.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            Color.gray.opacity(0.4),
                            lineWidth: 1
                        )
                }

                // MARK: - Clear Signature

                Button {
                    strokes.removeAll()
                    currentStroke = SignatureStroke()
                } label: {
                    Label(
                        "Clear Signature",
                        systemImage: "arrow.counterclockwise"
                    )
                }
                .disabled(!hasSignature)

                Spacer()

                // MARK: - Save Signature

                Button {
                    guard let imageData = makeSignatureData()
                    else {
                        return
                    }

                    onSave(imageData)
                    dismiss()

                } label: {
                    Label(
                        "Use Signature",
                        systemImage: "checkmark"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!hasSignature)

            }
            .padding()
            .navigationTitle("Sign Estimate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Draw Strokes on Screen

    private func draw(
        _ stroke: SignatureStroke,
        in context: GraphicsContext
    ) {
        guard let first = stroke.points.first else {
            return
        }

        var path = Path()
        path.move(to: first)

        if stroke.points.count == 1 {
            path.addLine(
                to: CGPoint(
                    x: first.x + 0.1,
                    y: first.y + 0.1
                )
            )
        } else {
            for point in stroke.points.dropFirst() {
                path.addLine(to: point)
            }
        }

        context.stroke(
            path,
            with: .color(.black),
            style: StrokeStyle(
                lineWidth: 2.5,
                lineCap: .round,
                lineJoin: .round
            )
        )
    }

    // MARK: - Export Signature as PNG

    private func makeSignatureData() -> Data? {

        let allStrokes = strokes + (
            currentStroke.points.isEmpty
                ? []
                : [currentStroke]
        )

        guard !allStrokes.isEmpty else {
            return nil
        }

        let imageSize = CGSize(
            width: 800,
            height: 300
        )

        let renderer = UIGraphicsImageRenderer(
            size: imageSize
        )

        let image = renderer.image { rendererContext in

            let context = rendererContext.cgContext

            UIColor.white.setFill()

            context.fill(
                CGRect(
                    origin: .zero,
                    size: imageSize
                )
            )

            // Canvas is 230 points high.
            // Scale the drawing to fit the PNG.

            let drawingWidth = canvasWidth
            
            context.scaleBy(
                x: imageSize.width / max(drawingWidth, 1),
                y: imageSize.height / 230
            )

            context.setStrokeColor(
                UIColor.black.cgColor
            )

            context.setLineWidth(2.5)
            context.setLineCap(.round)
            context.setLineJoin(.round)

            for stroke in allStrokes {

                guard let first = stroke.points.first else {
                    continue
                }

                context.beginPath()
                context.move(to: first)

                if stroke.points.count == 1 {
                    context.addLine(
                        to: CGPoint(
                            x: first.x + 0.1,
                            y: first.y + 0.1
                        )
                    )
                } else {
                    for point in stroke.points.dropFirst() {
                        context.addLine(to: point)
                    }
                }

                context.strokePath()
            }
        }

        return image.pngData()
    }
}
