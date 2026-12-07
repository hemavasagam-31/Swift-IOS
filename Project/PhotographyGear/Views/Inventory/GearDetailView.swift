import SwiftUI
import SwiftData

struct GearDetailView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = GearViewModel()
    @State private var confirm = false

    let item: GearItem

    var body: some View {

        List {

            Section {

                VStack(alignment: .leading, spacing: 14) {

                    GearPhotoView(item: item)
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)

                    Text(item.name)
                        .font(.title.bold())

                    StatusBadgeView(status: item.status)
                }
                .padding(.vertical)
            }

            Section("Details") {

                LabeledContent(
                    "Brand",
                    value: item.brand.isEmpty ? "Not set" : item.brand
                )

                LabeledContent(
                    "Model",
                    value: item.modelName.isEmpty ? "Not set" : item.modelName
                )

                LabeledContent(
                    "Serial Number",
                    value: item.serialNumber.isEmpty ? "Not set" : item.serialNumber
                )

                LabeledContent(
                    "Category",
                    value: item.category.rawValue
                )

                LabeledContent(
                    "Location",
                    value: item.location
                )

                LabeledContent(
                    "Purchase Date",
                    value: item.purchaseDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    )
                )

                LabeledContent(
                    "Status",
                    value: item.status.rawValue
                )
            }

            Section("Care & Organisation") {

                Button {

                    Task {

                        await vm.toggleFavorite(
                            item,
                            context: context
                        )
                    }

                } label: {

                    Label(
                        item.favorite
                        ? "Remove from Favourites"
                        : "Add to Favourites",

                        systemImage: item.favorite
                        ? "heart.fill"
                        : "heart"
                    )
                }
                .disabled(vm.busy)

                NavigationLink {

                    MaintenanceView(item: item)

                } label: {

                    Label(
                        "Maintenance History & Reminder",
                        systemImage: "wrench"
                    )
                }
                .disabled(vm.busy)
            }

            Section("Notes") {

                Text(
                    item.notes.isEmpty
                    ? "No notes"
                    : item.notes
                )
            }

            if vm.busy {

                HStack {

                    Spacer()

                    ProgressView("Updating equipment...")

                    Spacer()
                }
            }

            if !vm.error.isEmpty {

                Text(vm.error)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
        }

        .navigationTitle("Gear Details")

        .toolbar {

            ToolbarItemGroup(placement: .topBarTrailing) {

                NavigationLink {

                    EditGearView(item: item)

                } label: {

                    Image(systemName: "pencil")
                }
                .disabled(vm.busy)

                Button(role: .destructive) {

                    confirm = true

                } label: {

                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
                .disabled(vm.busy)
            }
        }

        .confirmationDialog(
            "Delete Gear?",
            isPresented: $confirm,
            titleVisibility: .visible
        ) {

            Button("Delete", role: .destructive) {

                Task {

                    if await vm.delete(
                        item,
                        context: context
                    ) {

                        dismiss()
                    }
                }
            }

            Button("Cancel", role: .cancel) {}

        } message: {

            Text(
                "Are you sure you want to remove \(item.name) from your inventory?"
            )
        }
    }
}