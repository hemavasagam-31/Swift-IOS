import SwiftUI
import Charts
import FirebaseAuth

struct AnalyticsView: View {

    let items: [GearItem]

    private var userItems: [GearItem] {
        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Equipment Overview")
                .font(.headline)

            if userItems.isEmpty {

                Text("No inventory data")
                    .foregroundStyle(.secondary)

            } else {

                Chart(GearStatus.allCases) { status in

                    SectorMark(
                        angle: .value(
                            "Gear",
                            userItems.filter {
                                $0.status == status
                            }.count
                        ),
                        innerRadius: .ratio(0.62),
                        angularInset: 2
                    )
                    .foregroundStyle(
                        by: .value("Status", status.rawValue)
                    )
                }
                .chartForegroundStyleScale([
                    "Ready": Color.green,
                    "In Bag": Color.blue,
                    "Needs Service": Color.orange
                ])
                .frame(height: 180)

                Text("Category Breakdown")
                    .font(.headline)

                Chart(GearCategory.allCases) { category in

                    BarMark(
                        x: .value(
                            "Count",
                            userItems.filter {
                                $0.category == category
                            }.count
                        ),
                        y: .value(
                            "Category",
                            category.rawValue
                        )
                    )
                    .foregroundStyle(.purple)
                }
                .frame(height: 170)
            }
        }
        .padding()
        .background(
            .purple.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }
}
