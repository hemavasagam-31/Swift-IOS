import SwiftUI

struct AppearanceView: View {
    @AppStorage("appearance") private var appearance = "System"
    var body: some View {
        Form { Picker("Theme", selection: $appearance) { ForEach(["System", "Light", "Dark"], id: \.self) { Text($0) } }.pickerStyle(.inline) }.navigationTitle("Appearance")
    }
}
