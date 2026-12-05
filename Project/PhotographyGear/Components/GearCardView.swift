import SwiftUI

struct GearCardView: View {
    let item: GearItem
    var body: some View {
        HStack(spacing: 12) {
            GearPhotoView(item: item).frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 4) { HStack { Text(item.name).font(.headline); if item.favorite { Image(systemName: "heart.fill").foregroundStyle(.purple) } }; Text(item.category.rawValue); Text("Location: \(item.location)") }.font(.caption).foregroundStyle(.primary)
            Spacer()
            StatusBadgeView(status: item.status)
        }.padding(.vertical, 5)
    }
}
