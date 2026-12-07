import SwiftUI
import SwiftData
import FirebaseAuth

struct FavoritesView: View {

    @Query private var items: [GearItem]

    private var userItems: [GearItem] {

        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    private var favoriteItems: [GearItem] {

        userItems.filter {
            $0.favorite
        }
    }

    var body: some View {

        List(favoriteItems) { item in

            NavigationLink {

                GearDetailView(item: item)

            } label: {

                GearCardView(item: item)
            }
        }
        .overlay {

            if favoriteItems.isEmpty {

                ContentUnavailableView(
                    "No Favourites",
                    systemImage: "heart",
                    description: Text(
                        "Mark gear as a favourite from its details."
                    )
                )
            }
        }
        .navigationTitle("Favourite Gear")
    }
}
