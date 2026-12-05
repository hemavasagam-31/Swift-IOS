import SwiftUI
import SwiftData

struct SearchFilterView: View {
    @Query(sort: \GearItem.createdAt, order: .reverse) private var items: [GearItem]
    @StateObject private var vm = GearViewModel()
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search name or notes", text: $vm.search)
                    if !vm.search.isEmpty { Button { vm.search = "" } label: { Image(systemName: "xmark.circle.fill") } }
                }.padding(12).background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                Text("Filter by Category").font(.headline)
                CategoryFilterView(selection: $vm.category)
                Picker("Status", selection: $vm.status) { Text("All").tag(nil as GearStatus?); ForEach(GearStatus.allCases) { Text($0.rawValue).tag(Optional($0)) } }
                Text("Results (\(vm.filtered(items).count))").font(.headline)
                ForEach(vm.filtered(items)) { item in NavigationLink { GearDetailView(item: item) } label: { GearCardView(item: item).padding(10).background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14)) }.buttonStyle(.plain) }
                if vm.filtered(items).isEmpty { ContentUnavailableView.search(text: vm.search) }
            }.padding()
        }.background(Color(.systemGroupedBackground)).navigationTitle("Search & Filter")
    }
}
