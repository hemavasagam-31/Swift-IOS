import SwiftUI
import SwiftData

struct GearFormView: View {

    @Environment(\.modelContext) private var context
    @ObservedObject var vm: GearFormViewModel

    let title: String
    let onSaved: () -> Void

    var body: some View {

        Form {

            Section("Equipment") {

                PhotoPickerView(data: $vm.imageData)

                TextField("Gear Name", text: $vm.name)

                TextField("Brand", text: $vm.brand)

                TextField("Model", text: $vm.modelName)

                TextField(
                    "Serial Number",
                    text: $vm.serialNumber
                )

                Picker("Category", selection: $vm.category) {

                    ForEach(GearCategory.allCases) {
                        Text($0.rawValue).tag($0)
                    }
                }

                TextField(
                    "Bag / Shelf Location",
                    text: $vm.location
                )

                DatePicker(
                    "Purchase Date",
                    selection: $vm.purchaseDate,
                    in: ...Date(),
                    displayedComponents: .date
                )

                Picker("Status", selection: $vm.status) {

                    ForEach(GearStatus.allCases) {
                        Text($0.rawValue).tag($0)
                    }
                }
            }
            .disabled(vm.busy)

            Section("Notes") {

                TextEditor(text: $vm.notes)
                    .frame(minHeight: 95)
            }
            .disabled(vm.busy)

            if !vm.error.isEmpty {

                Text(vm.error)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }

            Button {

                Task {

                    if await vm.save(context: context) {

                        Feedback.success()

                        onSaved()
                    }
                }

            } label: {

                HStack(spacing: 10) {

                    if vm.busy {

                        ProgressView()
                            .tint(.white)

                        Text("Saving...")

                    } else {

                        Text(title)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .disabled(vm.busy)
        }
    }
}