enum PaymentStatus {
    case success(amount: Double)
    case failed(reason: String)
    case pending
}

let payment = PaymentStatus.success(amount: 2500)

switch payment {
case .success(let amount):
    print("Payment successful: ₹\(amount)")

case .failed(let reason):
    print("Payment failed: \(reason)")

case .pending:
    print("Payment is pending")
}