import Foundation

struct Rectangle {
    var length: Double
    var width: Double
    
    var area: Double {
        return length * width
    }
    
    var perimeter: Double {
        return 2 * (length + width)
    }
}

print("Enter length: ", terminator: "")
let length = Double(readLine() ?? "") ?? 0.0

print("Enter width: ", terminator: "")
let width = Double(readLine() ?? "") ?? 0.0

let rect = Rectangle(length: length, width: width)

print("\n--- Rectangle Results ---")
print("Area: \(rect.area)")
print("Perimeter: \(rect.perimeter)")