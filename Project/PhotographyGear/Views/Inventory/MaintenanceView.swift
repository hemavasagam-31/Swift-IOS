import SwiftUI
import SwiftData

struct MaintenanceView: View {

    let item: GearItem

    @Environment(\.modelContext) private var context

    @StateObject private var vm = MaintenanceViewModel()

    var body: some View {

        Form {

            Section("Service History") {

                Text(
                    item.maintenanceLog.isEmpty
                    ? "No service records yet."
                    : item.maintenanceLog
                )

                TextField(
                    "Maintenance details",
                    text: $vm.note,
                    axis: .vertical
                )
                .disabled(vm.busy)

                Button("Add Service Record") {

                    Task {
                        await vm.addRecord(
                            item,
                            context: context
                        )
                    }
                }
                .disabled(vm.busy)
            }

            Section("Next Reminder") {

                if let date = item.reminderDate {

                    LabeledContent(
                        "Saved date",
                        value: date.formatted()
                    )
                }

                DatePicker(
                    "Service date",
                    selection: $vm.date,
                    in: Date()...
                )
                .disabled(vm.busy)

                Button("Schedule Reminder") {

                    Task {
                        await vm.schedule(
                            item,
                            context: context
                        )
                    }
                }
                .disabled(vm.busy)

                if item.reminderDate != nil {

                    Button(
                        "Cancel Reminder",
                        role: .destructive
                    ) {

                        Task {
                            await vm.cancel(
                                item,
                                context: context
                            )
                        }
                    }
                    .disabled(vm.busy)
                }
            }

            if vm.busy {

                HStack {

                    Spacer()

                    ProgressView("Updating maintenance...")

                    Spacer()
                }
            }
        }

        .navigationTitle("Maintenance")

        .alert(
            vm.message,
            isPresented: Binding(
                get: {
                    !vm.message.isEmpty
                },
                set: {
                    if !$0 {
                        vm.message = ""
                    }
                }
            )
        ) {

            Button("OK") {
                vm.message = ""
            }
        }
    }
}