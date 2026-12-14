struct BankAccount {
    var balance: Double

    mutating func deposit(amount: Double) {
        balance += amount
    }
}

var account = BankAccount(balance: 5000)

account.deposit(amount: 2000)

print(account.balance)