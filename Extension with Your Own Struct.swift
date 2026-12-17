struct Student {
    var name: String
    var marks: Int
}

extension Student {

    func displayDetails() {
        print("Name: \(name)")
        print("Marks: \(marks)")
    }
}

let student = Student(name: "Arun", marks: 90)
student.displayDetails()