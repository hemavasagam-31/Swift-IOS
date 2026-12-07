struct Student {
    var name: String
    var age: Int

    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }
}

let student1 = Student(name: "Arun", age: 21)

print(student1.name)
print(student1.age)