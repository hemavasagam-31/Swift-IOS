import SwiftUI
import SwiftData

struct ExportView: View {
    @Query(sort: \GearItem.createdAt, order: .reverse) private var items: [GearItem]
    @State private var file: URL?
    @State private var error = ""
    var body: some View {
        Form {
            LabeledContent("Inventory records", value: String(items.count))
            Button("Generate PDF Report") { generate(pdf: true) }
            Button("Generate CSV Report") { generate(pdf: false) }
            if let file { ShareLink(item: file) { Label("Share \(file.lastPathComponent)", systemImage: "square.and.arrow.up") } }
            if !error.isEmpty { Text(error).foregroundStyle(.red) }
            Text("PDF contains a concise equipment summary. CSV includes notes and maintenance history.").font(.footnote)
        }.navigationTitle("Export Inventory")
    }
    private func generate(pdf: Bool) {
        file = nil; error = ""
        do { file = try InventoryExportService.export(items, pdf: pdf); Feedback.success() }
        catch { self.error = error.localizedDescription }
    }
}
