import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Query private var items: [GearItem]
    var body: some View {
        List(items.filter { $0.favorite }) { item in
            NavigationLink { GearDetailView(item: item) } label: { GearCardView(item: item) }
        }.overlay { if !items.contains(where: { $0.favorite }) { ContentUnavailableView("No Favourites", systemImage: "heart", description: Text("Mark gear as a favourite from its details.")) } }.navigationTitle("Favourite Gear")
    }
}
