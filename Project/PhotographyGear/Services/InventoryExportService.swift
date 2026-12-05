import Foundation
import UIKit

@MainActor enum InventoryExportService {
    static func export(_ items: [GearItem], pdf: Bool) throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(pdf ? "Photography-Inventory.pdf" : "Photography-Inventory.csv")
        if pdf {
            let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
            let renderer = UIGraphicsPDFRenderer(bounds: bounds)
            try renderer.writePDF(to: url) { ctx in
                let heading: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 19), .foregroundColor: UIColor.systemPurple]
                let body: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.black]
                let pages = max(1, (items.count + 5) / 6)
                for page in 0..<pages {
                    ctx.beginPage()
                    ("Photography Gear Inventory" as NSString).draw(at: CGPoint(x: 36, y: 32), withAttributes: heading)
                    ("Total: \(items.count)  |  Page \(page + 1) of \(pages)" as NSString).draw(at: CGPoint(x: 36, y: 64), withAttributes: body)
                    for (index, item) in items.dropFirst(page * 6).prefix(6).enumerated() {
                        let row = "\(item.name) — \(item.status.rawValue)\n\(item.category.rawValue) | \(item.location)\nBrand: \(item.brand) | Model: \(item.modelName)\nSerial: \(item.serialNumber) | Purchased: \(item.purchaseDate.formatted(date: .abbreviated, time: .omitted))"
                        (row as NSString).draw(with: CGRect(x: 36, y: 105 + CGFloat(index) * 116, width: 523, height: 108), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: body, context: nil)
                    }
                }
            }
        } else {
            func cell(_ text: String) -> String {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                let safe = ["=", "+", "-", "@"].contains(String(trimmed.prefix(1))) ? "'" + text : text
                return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            }
            let header = "Name,Brand,Model,Serial,Category,Location,Purchase Date,Status,Notes,Favourite,Maintenance History"
            let rows = items.map { item in
                [item.name, item.brand, item.modelName, item.serialNumber, item.category.rawValue, item.location, item.purchaseDate.ISO8601Format(), item.status.rawValue, item.notes, item.favorite ? "Yes" : "No", item.maintenanceLog].map(cell).joined(separator: ",")
            }
            try ([header] + rows).joined(separator: "\r\n").write(to: url, atomically: true, encoding: .utf8)
        }
        return url
    }
}
