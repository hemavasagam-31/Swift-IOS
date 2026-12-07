import SwiftUI

struct CategoryFilterView: View {
    @Binding var selection: GearCategory?
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("All", category: nil)
                ForEach(GearCategory.allCases) { category in chip(category.rawValue, category: category) }
            }.padding(.vertical, 4)
        }
    }
    private func chip(_ title: String, category: GearCategory?) -> some View {
        Button { selection = category } label: {
            Text(title).font(.caption.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 9)
                .foregroundStyle(selection == category ? Color.white : Color.primary)
                .background(selection == category ? Color.purple : Color.gray.opacity(0.12), in: Capsule())
        }.buttonStyle(.plain)
    }
}
