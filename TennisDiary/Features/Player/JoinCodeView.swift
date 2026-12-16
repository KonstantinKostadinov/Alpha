import SwiftUI

struct JoinCodeView: View {
    @State private var code = ""
    @Environment(\.dismiss) private var dismiss

    /// Dummy lookup: any complete code finds the same coach.
    private var coach: Coach? { code.count == 6 ? SampleData.georgi : nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Въведи 6-символния код, който ти е дал треньорът.").multilineTextAlignment(.center)
                    CodeField(code: $code)
                    if let coach {
                        HStack {
                            PersonRow(name: coach.name, text: "\(coach.club) · \(coach.city)")
                            Spacer()
                            Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(.green).accessibilityHidden(true)
                        }
                        .padding(12)
                        .background(.fill.tertiary, in: .rect(cornerRadius: 20))
                        Button("Присъедини се") { dismiss() }.primaryAction()
                        Text("\(coach.name) ще вижда тренировките, записите и съветите ти от всички треньори.")
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Код от треньор")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(role: .close) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview { JoinCodeView() }
