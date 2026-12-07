import SwiftUI
import SwiftData
import FirebaseAuth

struct ExportView: View {

    @Query(sort: \GearItem.createdAt, order: .reverse)
    private var items: [GearItem]

    @State private var file: URL?
    @State private var error = ""

    private var userItems: [GearItem] {

        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    var body: some View {

        Form {

            LabeledContent(
                "Inventory records",
                value: String(userItems.count)
            )

            Button("Generate PDF Report") {
                generate(pdf: true)
            }
            .disabled(userItems.isEmpty)

            Button("Generate CSV Report") {
                generate(pdf: false)
            }
            .disabled(userItems.isEmpty)

            if userItems.isEmpty {

                Text("No inventory records available to export.")
                    .foregroundStyle(.secondary)
            }

            if let file {

                ShareLink(item: file) {

                    Label(
                        "Share \(file.lastPathComponent)",
                        systemImage: "square.and.arrow.up"
                    )
                }
            }

            if !error.isEmpty {

                Text(error)
                    .foregroundStyle(.red)
            }

            Text("PDF contains a concise equipment summary. CSV includes notes and maintenance history.")
                .font(.footnote)
        }
        .navigationTitle("Export Inventory")
        .task(id: Auth.auth().currentUser?.uid) {
            file = nil
            error = ""
        }
    }

    private func generate(pdf: Bool) {

        file = nil
        error = ""

        guard Auth.auth().currentUser != nil else {

            error = "Please login to export inventory."
            return
        }

        guard !userItems.isEmpty else {

            error = "No inventory records available."
            return
        }

        do {

            file = try InventoryExportService.export(
                userItems,
                pdf: pdf
            )

            Feedback.success()

        } catch {

            self.error = error.localizedDescription
        }
    }
}
