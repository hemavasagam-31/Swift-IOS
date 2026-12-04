import Foundation

class BankAccount {
    var accountHolder: String
    var balance: Double
    
    init(accountHolder: String, initialBalance: Double = 0.0) {
        self.accountHolder = accountHolder
        self.balance = initialBalance
    }
    
    func deposit(amount: Double) {
        guard amount > 0 else {
            print("Deposit amount must be greater than zero.")
            return
        }
        balance += amount
        print("Deposited ₹\(amount). New balance: ₹\(balance)")
    }
    
    func withdraw(amount: Double) {
        guard amount > 0 else {
            print("Withdrawal amount must be greater than zero.")
            return
        }
        
        if amount <= balance {
            balance -= amount
            print("Withdrew ₹\(amount). Remaining balance: ₹\(balance)")
        } else {
            print("Insufficient balance! Withdrawal of ₹\(amount) failed. Current balance: ₹\(balance)")
        }
    }
}

let account = BankAccount(accountHolder: "Ananya", initialBalance: 5000.0)

account.deposit(amount: 1500.0) 
account.withdraw(amount: 2000.0) 
account.withdraw(amount: 6000.0) 