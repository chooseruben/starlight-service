
import Foundation
import UIKit

enum EstimatePDFGenerator {

    enum PDFError: Error {
        case emptyCart
    }

    static func generate(
        cart: EstimateCartDraft,
        company: CompanyProfile,
        issuedEstimateNumber: String? = nil,
        issuedDate: Date? = nil
    ) throws -> URL {


        guard !cart.items.isEmpty else {
            throw PDFError.emptyCart
        }

        let page = CGRect(
            x: 0, y: 0, width: 612, height: 792
        )
        let margin: CGFloat = 40

        let format = UIGraphicsPDFRendererFormat()
        let isIssued = issuedEstimateNumber != nil
        format.documentInfo = [
            kCGPDFContextTitle as String:
                isIssued
                    ? "Starlight Plumbing Estimate"
                    : "Starlight Plumbing Draft Estimate",
            kCGPDFContextCreator as String:
                "StarLight Service"
        ]


        let renderer = UIGraphicsPDFRenderer(
            bounds: page,
            format: format
        )

        // Load saved estimate details for this appointment
        var details = EstimateDetailsStore.load(
            for: cart.appointmentID
        )

        // Use the current job address unless a custom
        // estimate address has been selected.
        if details.serviceAddressOverridden != true {

            if let data = UserDefaults.standard.data(
                forKey: "savedPlumbingAppointments"
            ),
            let appointments = try? JSONDecoder().decode(
                [PlumbingAppointment].self,
                from: data
            ),
            let appointment = appointments.first(
                where: { $0.id == cart.appointmentID }
            ) {
                details.serviceAddress = appointment.address
            }
        }

        let pdfData = renderer.pdfData { context in


            var y: CGFloat = margin

            func newPage() {
                context.beginPage()
                y = margin
            }

            func drawText(
                _ value: String,
                x: CGFloat = 40,
                width: CGFloat = 532,
                font: UIFont = .systemFont(ofSize: 11),
                color: UIColor = .black
            ) {
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color
                ]

                let text = value as NSString

                let measured = text.boundingRect(
                    with: CGSize(
                        width: width,
                        height: 10000
                    ),
                    options: [
                        .usesLineFragmentOrigin,
                        .usesFontLeading
                    ],
                    attributes: attributes,
                    context: nil
                )

                let height = max(
                    ceil(measured.height) + 3,
                    font.lineHeight + 3
                )

                if y + height > page.height - margin {
                    newPage()
                }

                text.draw(
                    with: CGRect(
                        x: x,
                        y: y,
                        width: width,
                        height: height
                    ),
                    options: [
                        .usesLineFragmentOrigin,
                        .usesFontLeading
                    ],
                    attributes: attributes,
                    context: nil
                )

                y += height
            }

            func divider() {
                if y + 15 > page.height - margin {
                    newPage()
                }

                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: y + 6))
                line.addLine(
                    to: CGPoint(
                        x: page.width - margin,
                        y: y + 6
                    )
                )

                UIColor.systemGray4.setStroke()
                line.lineWidth = 0.7
                line.stroke()
                y += 18
            }

            newPage()

            // MARK: - Company Branding

            let logo = company.logoData.flatMap {
                UIImage(data: $0)
            } ?? UIImage(named: "StarlightLogo")

            if let logo {
                let availableWidth: CGFloat = 190
                let availableHeight: CGFloat = 75

                let imageSize = logo.size
                let scale = min(
                    availableWidth / max(imageSize.width, 1),
                    availableHeight / max(imageSize.height, 1)
                )

                let width = imageSize.width * scale
                let height = imageSize.height * scale

                logo.draw(
                    in: CGRect(
                        x: margin,
                        y: y,
                        width: width,
                        height: height
                    )
                )

                y += height + 12
            }

            drawText(
                company.name,
                font: .boldSystemFont(ofSize: 19)
            )

            for detail in [
                company.phone,
                company.email,
                company.address,
                company.website,
                company.licenseNumber.isEmpty
                    ? ""
                    : "License: \(company.licenseNumber)"
            ] {
                if !detail.isEmpty {
                    drawText(
                        detail,
                        font: .systemFont(ofSize: 10),
                        color: .darkGray
                    )
                }
            }

            y += 12
            divider()

            // MARK: - Estimate Header

            drawText(
                isIssued ? "ESTIMATE" : "ESTIMATE — DRAFT",
                font: .boldSystemFont(ofSize: 18)
            )


            drawText(
                "Estimate #: \(issuedEstimateNumber ?? details.estimateNumber)",
                font: .boldSystemFont(ofSize: 11)
            )

            drawText(
                "Valid Until: " +
                details.expirationDate.formatted(
                    date: .abbreviated,
                    time: .omitted
                ),
                font: .systemFont(ofSize: 11)
            )
            
            let dateText = details.createdDate.formatted(
                date: .abbreviated,
                time: .omitted
            )

            drawText(
                "Prepared: \(dateText)",
                color: .darkGray
            )
            
            if let issuedDate {
                drawText(
                    "Issued: " + issuedDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ),
                    color: .darkGray
                )
            }


            y += 10

            drawText(
                "PREPARED FOR",
                font: .boldSystemFont(ofSize: 10),
                color: .darkGray
            )

            drawText(
                cart.customerName,
                font: .boldSystemFont(ofSize: 14)
            )

            drawText("Job: \(cart.jobName)")

            drawText(
                "Job Date: " + cart.jobDate.formatted(
                    date: .abbreviated,
                    time: .shortened
                )
            )

            // MARK: - Service Address

            if !details.serviceAddress.isEmpty {
                y += 8

                drawText(
                    "SERVICE ADDRESS",
                    font: .boldSystemFont(ofSize: 11)
                )

                drawText(details.serviceAddress)
            }

            // MARK: - Scope of Work

            if !details.scopeOfWork.isEmpty {
                y += 12
                divider()

                drawText(
                    "SCOPE OF WORK",
                    font: .boldSystemFont(ofSize: 12)
                )

                y += 5

                drawText(details.scopeOfWork)
            }

            y += 12
            divider()

            // MARK: - Itemized Services


            // MARK: - Itemized Services

            drawText(
                "SERVICES & MATERIALS",
                font: .boldSystemFont(ofSize: 13)
            )

            y += 8

            for (index, item) in cart.items.enumerated() {

                if y > page.height - 155 {
                    newPage()
                }

                drawText(
                    "\(index + 1). \(item.serviceName)",
                    font: .boldSystemFont(ofSize: 12)
                )

                if item.pricingOption != "Custom" {
                    drawText(
                        "Option: \(item.pricingOption)",
                        font: .systemFont(ofSize: 10),
                        color: .darkGray
                    )
                }

                if !item.description.isEmpty {
                    drawText(
                        item.description,
                        font: .systemFont(ofSize: 10),
                        color: .darkGray
                    )
                }

                drawText(
                    "Qty: \(item.quantity) \(item.unitLabel)"
                )

                drawText(
                    "Unit Price: " +
                    PriceBookPricingStore.formatted(
                        item.unitPrice
                    )
                )

                drawText(
                    "Line Total: " +
                    EstimateCartStore.money(item.lineTotal),
                    font: .boldSystemFont(ofSize: 11)
                )

                y += 8
                divider()
            }

            // MARK: - Total

            if y > page.height - 130 {
                newPage()
            }

            drawText(
                "ESTIMATED SUBTOTAL",
                font: .boldSystemFont(ofSize: 12)
            )

            drawText(
                EstimateCartStore.money(cart.subtotal),
                font: .boldSystemFont(ofSize: 20)
            )
            
            // MARK: - Estimate Conditions

            if !details.exclusions.isEmpty {
                y += 12
                divider()

                drawText(
                    "EXCLUSIONS",
                    font: .boldSystemFont(ofSize: 12)
                )

                y += 5

                drawText(details.exclusions)
            }

            if !details.warranty.isEmpty {
                y += 12
                divider()

                drawText(
                    "WARRANTY",
                    font: .boldSystemFont(ofSize: 12)
                )

                y += 5

                drawText(details.warranty)
            }

            if !details.termsAndConditions.isEmpty {
                y += 12
                divider()

                drawText(
                    "TERMS & CONDITIONS",
                    font: .boldSystemFont(ofSize: 12)
                )

                y += 5

                drawText(details.termsAndConditions)
            }


            y += 14

            if isIssued {
                drawText(
                    "This estimate reflects the services and " +
                    "amounts listed above. Customer approval " +
                    "and applicable terms are handled separately. " +
                    "This document is not a payment receipt.",
                    font: .systemFont(ofSize: 9),
                    color: .darkGray
                )
            } else {
                drawText(
                    "Draft only. Taxes, discounts, and other " +
                    "adjustments have not been configured. " +
                    "This document is not an invoice or a " +
                    "signed agreement.",
                    font: .systemFont(ofSize: 9),
                    color: .darkGray
                )
            }

        }

        let filename = "Starlight-Estimate-\(UUID().uuidString).pdf"

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(filename)

        try pdfData.write(
            to: url,
            options: .atomic
        )

        return url
    }
}
