class Car {
    var brand: String
    var model: String

    init(brand: String, model: String) {
        self.brand = brand
        self.model = model
    }

    func displayDetails() {
        print("Brand: \(brand)")
        print("Model: \(model)")
    }
}

let car1 = Car(brand: "BMW", model: "M5")

car1.displayDetails()