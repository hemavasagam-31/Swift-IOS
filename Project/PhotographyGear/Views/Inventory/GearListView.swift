import SwiftUI
import SwiftData

struct GearListView: View {

    @Environment(\.modelContext) private var context

    @Query(
        sort: \GearItem.createdAt,
        order: .reverse
    )
    private var items: [GearItem]

    @StateObject private var vm = GearViewModel()

    @State private var adding = false

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 12) {

                HStack {

                    Image(systemName: "magnifyingglass")

                    TextField(
                        "Search gear...",
                        text: $vm.search
                    )
                }
                .padding(12)
                .background(
                    Color.gray.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 12)
                )

                CategoryFilterView(
                    selection: $vm.category
                )

                if vm.busy {

                    ProgressView("Loading equipment...")
                        .frame(maxWidth: .infinity)
                        .padding()
                }

                if !vm.error.isEmpty {

                    Text(vm.error)
                        .foregroundStyle(.red)
                        .font(.footnote)

                    Button("Try Again") {

                        Task {
                            await vm.fetchGears(context: context)
                        }
                    }
                    .disabled(vm.busy)
                }

                ForEach(vm.filtered(items)) { item in

                    NavigationLink {

                        GearDetailView(item: item)

                    } label: {

                        HStack {

                            GearCardView(item: item)

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .background(
                            Color(.systemBackground),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                    }
                    .buttonStyle(.plain)
                }

                if vm.filtered(items).isEmpty && !vm.busy {

                    ContentUnavailableView(
                        "No gear found",
                        systemImage: "camera"
                    )
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("My Gear")

        .task {

            await vm.fetchGears(context: context)
        }

        .refreshable {

            await vm.fetchGears(context: context)
        }

        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Menu {

                    Button("All Statuses") {
                        vm.status = nil
                    }

                    ForEach(GearStatus.allCases) { status in

                        Button(status.rawValue) {
                            vm.status = status
                        }
                    }

                    Button("Refresh") {

                        Task {
                            await vm.fetchGears(context: context)
                        }
                    }

                    Button("Add Gear") {
                        adding = true
                    }

                } label: {

                    Image(
                        systemName: "line.3.horizontal.decrease"
                    )
                }
            }
        }

        .sheet(isPresented: $adding) {

            NavigationStack {

                AddGearView()
            }
        }
    }
}