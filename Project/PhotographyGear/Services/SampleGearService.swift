import Foundation
import SwiftData

@MainActor struct SampleGearService {
    static func seedIfNeeded(context: ModelContext) throws {
        let key = "sampleInventorySeededV2"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        guard try context.fetchCount(FetchDescriptor<GearItem>()) == 0 else {
            UserDefaults.standard.set(true, forKey: key)
            return
        }
        let records: [(String, GearCategory, String, GearStatus, String)] = [
            ("Sony A7 III", .camera, "Camera Bag 1", .ready, "Main camera for outdoor shoots. Firmware updated."),
            ("Canon 50mm f/1.8", .lens, "Shelf 2", .inBag, "Portrait prime lens."),
            ("Manfrotto Tripod", .tripod, "Studio", .ready, "Quick release plate attached."),
            ("Godox SL60W", .lighting, "Shelf 3", .service, "Check cooling fan."),
            ("Nikon Z6 II", .camera, "Camera Bag 2", .ready, "Full frame mirrorless camera."),
            ("Canon EOS R5", .camera, "Shelf 1", .ready, "Backup camera."),
            ("Sony 24-70mm f/2.8", .lens, "Lens Bag", .ready, "General purpose zoom."),
            ("Sigma 85mm f/1.4", .lens, "Shelf 2", .ready, "Portrait photography."),
            ("Tamron 70-200mm", .lens, "Camera Bag 2", .inBag, "Telephoto zoom."),
            ("Godox V860III", .lighting, "Lighting Bag", .ready, "Battery charged."),
            ("Neewer LED Panel", .lighting, "Shelf 3", .service, "Inspect power adapter."),
            ("Benro Travel Tripod", .tripod, "Studio", .ready, "Travel kit.")
        ]
        for (index, record) in records.enumerated() {
            let item = GearItem(name: record.0, category: record.1, location: record.2, purchaseDate: Date(timeIntervalSince1970: 1679270400 + Double(index) * 86400 * 25), status: record.3, notes: record.4)
            item.brand = String(record.0.split(separator: " ").first ?? "")
            item.modelName = String(record.0.split(separator: " ").dropFirst().joined(separator: " "))
            item.createdAt = Date().addingTimeInterval(-Double(index) * 86400)
            context.insert(item)
        }
        try GearRepository(context: context).save()
        UserDefaults.standard.set(true, forKey: key)
    }
}
