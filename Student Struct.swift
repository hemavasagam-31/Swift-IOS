import Foundation

struct Student {
    var name: String
    var rollNumber: Int
    var marks: Double
    
    func displayDetails() {
        print("Name: \(name), Roll Number: \(rollNumber), Marks: \(marks)")
    }
}

func getStudentInput(studentNumber: Int) -> Student {
    print("\n--- Enter details for Student \(studentNumber) ---")
    
    print("Enter Name: ", terminator: "")
    let name = readLine() ?? "Unknown"
    
    print("Enter Roll Number: ", terminator: "")
    let rollNumber = Int(readLine() ?? "") ?? 0
    
    print("Enter Marks: ", terminator: "")
    let marks = Double(readLine() ?? "") ?? 0.0
    
    return Student(name: name, rollNumber: rollNumber, marks: marks)
}

let student1 = getStudentInput(studentNumber: 1)
let student2 = getStudentInput(studentNumber: 2)

print("\n--- Student Details ---")
student1.displayDetails()
student2.displayDetails()

let averageMarks = (student1.marks + student2.marks) / 2.0
print("\nAverage Marks: \(averageMarks)")