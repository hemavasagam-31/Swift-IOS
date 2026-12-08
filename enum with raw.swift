enum UserRole: String {
    case admin = "Administrator"
    case photographer = "Photographer"
    case viewer = "Viewer"
}

let role = UserRole.photographer

print(role.rawValue)