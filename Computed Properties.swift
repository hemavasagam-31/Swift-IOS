struct Rectangle {
    var length: Double
    var width: Double

    var area: Double {
        return length * width
    }
}

let rectangle = Rectangle(length: 10, width: 5)

print(rectangle.area)