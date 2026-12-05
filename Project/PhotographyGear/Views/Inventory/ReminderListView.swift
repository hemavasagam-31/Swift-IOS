import SwiftUI
import SwiftData

struct ReminderListView: View {
    @Query private var items: [GearItem]
    var body: some View {
        List {
            Section("Scheduled") {
                ForEach(items.filter { $0.reminderDate != nil }.sorted { ($0.reminderDate ?? .distantFuture) < ($1.reminderDate ?? .distantFuture) }) { item in
                    NavigationLink { MaintenanceView(item: item) } label: { VStack(alignment: .leading) { Text(item.name); if let date = item.reminderDate { Text(date.formatted()).font(.caption) } } }
                }
            }
            Section("Needs Service") {
                ForEach(items.filter { $0.status == .service }) { item in
                    NavigationLink { MaintenanceView(item: item) } label: { GearCardView(item: item) }
                }
            }
        }.navigationTitle("Reminders")
    }
}
