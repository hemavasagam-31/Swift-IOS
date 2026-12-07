import Foundation

struct CloudGearItem: Codable, Identifiable {

    var id: String

    var gearName: String
    var brand: String?
    var modelName: String?
    var serialNumber: String?

    var category: String
    var location: String
    var purchaseDate: Date?
    var status: String
    var notes: String?

    var favorite: Bool?
    var imageURL: String?

    var reminderDate: Date?
    var reminderID: String?
    var maintenanceLog: String?

    var createdAt: Date?

    init(gear: GearItem, id: String = UUID().uuidString) {

        self.id = id

        self.gearName = gear.name
        self.brand = gear.brand
        self.modelName = gear.modelName
        self.serialNumber = gear.serialNumber

        self.category = gear.categoryRaw
        self.location = gear.location
        self.purchaseDate = gear.purchaseDate
        self.status = gear.statusRaw
        self.notes = gear.notes

        self.favorite = gear.favorite
        self.imageURL = nil

        self.reminderDate = gear.reminderDate
        self.reminderID = gear.reminderID
        self.maintenanceLog = gear.maintenanceLog

        self.createdAt = gear.createdAt
    }
}