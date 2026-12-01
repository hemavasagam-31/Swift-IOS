struct Camera {
    var brand: String
    var model: String
    var price: Double
}

let camera1 = Camera(
    brand: "Canon",
    model: "EOS R6",
    price: 250000
)

print(camera1.brand)
print(camera1.model)
print(camera1.price)