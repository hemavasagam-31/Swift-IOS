import SwiftUI

struct ProfileView: View {

    @StateObject private var vm = ProfileViewModel()

    var body: some View {

        Form {

            Section {

                VStack(spacing: 12) {

                    PhotoPickerView(data: $vm.photoData)

                    Text(vm.name)
                        .font(.title2.bold())

                    Text(vm.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .disabled(vm.busy)
            }

            Section("Personal Details") {

                TextField("Full Name", text: $vm.name)

                LabeledContent("Email", value: vm.email)

                TextField("Phone Number", text: $vm.phone)
                    .keyboardType(.phonePad)

                TextField("Location", text: $vm.location)

                TextField(
                    "About Me",
                    text: $vm.bio,
                    axis: .vertical
                )
                .lineLimit(2...4)
            }
            .disabled(vm.busy)

            Section {

                Button {

                    Task {
                        await vm.save()
                    }

                } label: {

                    HStack {

                        Spacer()

                        if vm.busy {

                            ProgressView()

                        } else {

                            Text("Save Profile")
                        }

                        Spacer()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.busy)
            }
        }
        .navigationTitle("Profile")
        .task {

            await vm.loadProfile()
        }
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
