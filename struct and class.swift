import Foundation

struct Mobile {
    var brand: String
}

class Laptop {
    var brand: String
    
    init(brand: String) {
        self.brand = brand
    }
}

print("Enter initial Mobile brand: ", terminator: "")
let initialMobileBrand = readLine() ?? "Apple"
var mobile1 = Mobile(brand: initialMobileBrand)

print("Enter initial Laptop brand: ", terminator: "")
let initialLaptopBrand = readLine() ?? "Dell"
var laptop1 = Laptop(brand: initialLaptopBrand)

var mobile2 = mobile1
var laptop2 = laptop1

print("\nEnter new brand for copied Mobile: ", terminator: "")
mobile2.brand = readLine() ?? "Samsung"

print("Enter new brand for copied Laptop: ", terminator: "")
laptop2.brand = readLine() ?? "MacBook"

print("\n--- Struct (Value Type) ---")
print("Original Mobile: \(mobile1.brand)")
print("Copied Mobile:   \(mobile2.brand)")

print("\n--- Class (Reference Type) ---")
print("Original Laptop: \(laptop1.brand)")
print("Copied Laptop:   \(laptop2.brand)")