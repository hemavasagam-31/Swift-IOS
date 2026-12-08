enum GearStatus {
    case ready
    case inBag
    case needsService
}

let status: GearStatus = .needsService

switch status {
case .ready:
    print("Camera is ready to use")

case .inBag:
    print("Camera is inside the bag")

case .needsService:
    print("Camera needs maintenance")
}