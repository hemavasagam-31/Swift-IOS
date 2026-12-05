import SwiftUI
import SwiftData

struct GearListView: View {
    @Query(sort: \GearItem.createdAt, order: .reverse) private var items: [GearItem]
    @StateObject private var vm = GearViewModel()
    @State private var adding = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack { Image(systemName: "magnifyingglass"); TextField("Search gear by name or notes...", text: $vm.search) }
                    .padding(12).background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                CategoryFilterView(selection: $vm.category)
                ForEach(vm.filtered(items)) { item in
                    NavigationLink { GearDetailView(item: item) } label: {
                        HStack { GearCardView(item: item); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary) }
                            .padding(10).background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
                    }.buttonStyle(.plain)
                }
                if vm.filtered(items).isEmpty { ContentUnavailableView("No gear found", systemImage: "camera") }
            }.padding()
        }.background(Color(.systemGroupedBackground)).navigationTitle("My Gear")
        .toolbar {
            Menu { Button("All Statuses") { vm.status = nil }; ForEach(GearStatus.allCases) { status in Button(status.rawValue) { vm.status = status } }; Button("Add Gear") { adding = true } } label: { Image(systemName: "line.3.horizontal.decrease") }
        }.sheet(isPresented: $adding) { NavigationStack { AddGearView() } }
    }
}
