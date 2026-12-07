import Foundation
import FirebaseAuth

@MainActor
struct DashboardViewModel {

    let items: [GearItem]

    var userItems: [GearItem] {

        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    var total: Int {
        userItems.count
    }

    var categories: Int {
        Set(userItems.map { $0.categoryRaw }).count
    }

    var ready: Int {
        userItems.filter {
            $0.status == .ready
        }.count
    }

    var service: Int {
        userItems.filter {
            $0.status == .service
        }.count
    }

    var favorites: Int {
        userItems.filter {
            $0.favorite
        }.count
    }

    var recent: [GearItem] {
        Array(
            userItems.sorted {
                $0.createdAt > $1.createdAt
            }.prefix(3)
        )
    }
}