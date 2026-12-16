import SwiftUI

struct GroupView: View {
    @State private var members = SampleData.groupMembers
    private let code = SampleData.groupCode
    private let seats = 6

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Групов абонамент").font(.headline)
                    Text("Активен · подновява се на 9 яну 2027").font(.subheadline).foregroundStyle(.secondaryText)
                    ProgressView(value: Double(members.count), total: Double(seats)).accessibilityHidden(true)
                    Text("\(members.count) от \(seats) места").font(.footnote).foregroundStyle(.secondaryText)
                }
                .padding(.vertical, 4)
            }
            Section {
                CodeTiles(code: code).padding(.vertical, 4)
                CopyButton(code: code)
                ShareLink("Сподели линк", item: String(localized: "Код за групата ми в Тенис дневник: \(code)"))
            } header: { SectionHeader("Код за групата") }
            Section {
                ForEach(members) { member in
                    PersonRow(name: member.name, text: member.detail)
                        .swipeActions {
                            if !member.isOwner {
                                Button("Премахни", role: .destructive) { members.removeAll { $0.id == member.id } }
                            }
                        }
                }
            } header: { SectionHeader("Членове") } footer: {
                SectionFooter("Плъзни наляво, за да премахнеш член. Ако абонаментът изтече, рекламите се връщат на всички. Член с личен абонамент трябва да го прекрати сам.")
            }
        }
        .navigationTitle("Моята група")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview { NavigationStack { GroupView() } }
