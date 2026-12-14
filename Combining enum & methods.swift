enum GearStatus {
    case ready
    case inBag
    case needsService
}

struct Camera {

    var brand: String
    var price: Double
    var status: GearStatus

    // Computed property
    var discountedPrice: Double {
        return price * 0.90
    }

    // Method
    func displayDetails() {
        print("Brand: \(brand)")
        print("Original Price: ₹\(price)")
        print("Discounted Price: ₹\(discountedPrice)")

        switch status {
        case .ready:
            print("Status: Ready")

        case .inBag:
            print("Status: In Bag")

        case .needsService:
            print("Status: Needs Service")
        }
    }
}

let camera = Camera(
    brand: "Canon",
    price: 200000,
    status: .ready
)

camera.displayDetails()