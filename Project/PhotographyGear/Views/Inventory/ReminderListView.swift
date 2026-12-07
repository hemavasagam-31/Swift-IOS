import SwiftUI
import SwiftData
import FirebaseAuth

struct ReminderListView: View {

    @Query private var items: [GearItem]

    private var userItems: [GearItem] {
        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    private var scheduledItems: [GearItem] {
        userItems
            .filter { $0.reminderDate != nil }
            .sorted {
                ($0.reminderDate ?? .distantFuture) <
                ($1.reminderDate ?? .distantFuture)
            }
    }

    private var serviceItems: [GearItem] {
        userItems.filter {
            $0.status == .service
        }
    }

    var body: some View {

        List {

            Section("Scheduled") {

                if scheduledItems.isEmpty {

                    Text("No scheduled reminders")
                        .foregroundStyle(.secondary)

                } else {

                    ForEach(scheduledItems) { item in

                        NavigationLink {

                            MaintenanceView(item: item)

                        } label: {

                            VStack(alignment: .leading) {

                                Text(item.name)

                                if let date = item.reminderDate {

                                    Text(date.formatted())
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
            }

            Section("Needs Service") {

                if serviceItems.isEmpty {

                    Text("No equipment needs service")
                        .foregroundStyle(.secondary)

                } else {

                    ForEach(serviceItems) { item in

                        NavigationLink {

                            MaintenanceView(item: item)

                        } label: {

                            GearCardView(item: item)
                        }
                    }
                }
            }
        }
        .navigationTitle("Reminders")
    }
}
