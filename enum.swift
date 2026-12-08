enum GearStatus {
    case ready
    case inBag
    case needsService
}

var cameraStatus: GearStatus = .ready

print(cameraStatus)

cameraStatus = .inBag

print(cameraStatus)