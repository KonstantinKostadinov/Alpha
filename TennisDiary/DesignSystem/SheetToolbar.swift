import SwiftUI

extension View {
    /// Close on the left, prominent checkmark on the right. The checkmark runs the action and closes the sheet.
    /// With `hasChanges`, closing asks first, so a swipe can't throw away a long text.
    func sheetToolbar(
        confirm title: LocalizedStringKey, isDisabled: Bool = false, hasChanges: Bool = false, action: @escaping () -> Void
    ) -> some View {
        modifier(SheetToolbar(title: title, isDisabled: isDisabled, hasChanges: hasChanges, action: action))
    }
}

private struct SheetToolbar: ViewModifier {
    let title: LocalizedStringKey
    let isDisabled: Bool
    let hasChanges: Bool
    let action: () -> Void
    @State private var asksToDiscard = false
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { if hasChanges { asksToDiscard = true } else { dismiss() } }
                        .alert("Да отхвърлим промените?", isPresented: $asksToDiscard) {
                            Button("Отхвърли промените", role: .destructive) { dismiss() }
                            Button("Продължи да пишеш", role: .cancel) { }
                        }
                }
                ToolbarItem(placement: .confirmationAction) {
                    // No .confirm role: it forces a white checkmark, too faint on the light accent of dark mode.
                    Button {
                        action()
                        dismiss()
                    } label: {
                        if isDisabled { Image(systemName: "checkmark") } else { Image(systemName: "checkmark").foregroundStyle(.onAccent) }
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(isDisabled)
                    .accessibilityLabel(title)
                }
            }
    }
}
