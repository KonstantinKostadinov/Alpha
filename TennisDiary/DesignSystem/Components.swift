import SwiftUI

/// Side by side normally, stacked at accessibility text sizes, where two columns no longer fit.
struct AdaptiveStack<Content: View>: View {
    var alignment = VerticalAlignment.center
    var spacing: CGFloat = 12
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

// MARK: Text

struct SectionHeader: View {
    let title: Text
    init(_ title: LocalizedStringKey) { self.title = Text(title) }
    /// For dates and names, which are already in the right language.
    init(verbatim title: String) { self.title = Text(verbatim: title) }

    var body: some View {
        title
            .font(.footnote)
            .textCase(.uppercase)
            .foregroundStyle(Color.secondaryText)
    }
}

struct SectionFooter: View {
    let text: LocalizedStringKey
    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(Color.secondaryText)
    }
}

struct ErrorLine: View {
    let text: LocalizedStringKey

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote)
            .foregroundStyle(.danger)
    }
}

/// Title and second line, the most common row content.
struct TwoLines: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(detail).font(.subheadline).foregroundStyle(.secondaryText)
        }
    }
}

// MARK: Buttons

/// The system prominent button with a readable label: white on the light accent, black on the dark one.
struct ProminentStyle: PrimitiveButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role, action: configuration.trigger) {
            if isEnabled { configuration.label.foregroundStyle(.onAccent) } else { configuration.label }
        }
        .buttonStyle(.borderedProminent)
    }
}

extension View {
    /// The one main action of a screen. Solid, because it sits in the content.
    func primaryAction() -> some View {
        buttonStyle(ProminentStyle())
            .fontWeight(.semibold)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .buttonSizing(.flexible)
    }

    func secondaryAction() -> some View {
        buttonStyle(.bordered)
            .fontWeight(.semibold)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .buttonSizing(.flexible)
    }
}

struct CopyButton: View {
    let code: String
    @State private var copied = false

    var body: some View {
        Button(copied ? "Копирано" : "Копирай кода", systemImage: copied ? "checkmark" : "doc.on.doc") {
            Platform.copy(code)
            copied = true
        }
        .sensoryFeedback(.success, trigger: copied) { _, new in new }
        .task(id: copied) {
            guard copied, (try? await Task.sleep(for: .seconds(2))) != nil else { return }
            copied = false
        }
    }
}

// MARK: People

/// Grey initials, as in Contacts.
struct Monogram: View {
    let name: String
    let baseSize: CGFloat
    @ScaledMetric private var scale = 1.0

    init(_ name: String, size: CGFloat = 40) {
        self.name = name
        baseSize = size
    }

    /// Grows a little with the text, but leaves the room to the text.
    private var size: CGFloat { baseSize * min(scale, 1.4) }

    private var initials: String { name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined() }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Color.gray.gradient, in: .circle)
            .accessibilityHidden(true)
    }
}

/// The user's photo, or their initials.
struct Avatar: View {
    let name: String
    let photo: Data?
    var size: CGFloat = 60

    var body: some View {
        if let photo, let image = Platform.image(from: photo) {
            image.resizable().scaledToFill()
                .frame(width: size, height: size)
                .clipShape(.circle)
                .accessibilityIgnoresInvertColors()
                .accessibilityHidden(true)
        } else {
            Monogram(name, size: size)
        }
    }
}

struct PersonRow: View {
    let name: String
    var sports: [Sport] = []
    var text: String?

    var body: some View {
        AdaptiveStack {
            Monogram(name)
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                SportTags(sports: sports, text: text)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Large centred monogram, name and sports at the top of a person's screen.
struct PersonHero: View {
    let name: String
    var photo: Data?
    let sports: [Sport]
    var subtitle: String?
    var footnote: String?

    var body: some View {
        VStack(spacing: 8) {
            Avatar(name: name, photo: photo, size: 88)
            Text(name).font(.title.bold())
            if let subtitle { Text(subtitle).foregroundStyle(.secondaryText) }
            SportTags(sports: sports)
            if let footnote { Text(footnote).font(.subheadline).foregroundStyle(.secondaryText) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)   // wrap long names instead of cutting them
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: Numbers and dates

/// Weekday over day number, in front of a row.
struct DayBadge: View {
    let date: Date

    var body: some View {
        VStack(spacing: 2) {
            Text(date.weekday).font(.caption.weight(.semibold)).textCase(.uppercase).foregroundStyle(.tint)
            Text(date, format: .dateTime.day()).font(.title3)
        }
        .frame(minWidth: 32)
        .accessibilityElement()
        .accessibilityLabel(date.longDay)
    }
}

/// Cards side by side, stacked at accessibility text sizes.
struct StatsRow<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 10))
        layout { content }
    }
}

struct StatCard: View {
    let value: String
    let title: LocalizedStringKey
    /// A single word must shrink to one line, otherwise it breaks in the middle.
    var lines = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.title.bold())
            Text(title).font(.caption).foregroundStyle(.secondaryText).lineLimit(lines).minimumScaleFactor(0.7)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

// MARK: Symbols

struct AppLogo: View {
    var body: some View {
        Image(systemName: "tennisball.fill")
            .font(.system(size: 52))
            .foregroundStyle(.ball)
            .frame(width: 96, height: 96)
            .background(.tint, in: .rect(cornerRadius: 24))
            .accessibilityHidden(true)
    }
}

/// Icon tile as in the Settings app. Profile only.
struct SymbolTile: View {
    let systemImage: String
    var color: Color = .accentColor
    @ScaledMetric private var scale = 1.0
    private var size: CGFloat { 30 * min(scale, 1.4) }

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.55))
            .foregroundStyle(color == .accentColor ? Color.onAccent : .white)
            .frame(width: size, height: size)
            .background(color, in: .rect(cornerRadius: 8))
    }
}

struct RatingStars: View {
    @Binding var rating: Int
    var isEditable = true

    var body: some View {
        HStack(spacing: isEditable ? 0 : 4) {
            ForEach(1...5, id: \.self) { value in
                let star = Image(systemName: value <= rating ? "star.fill" : "star").foregroundStyle(.clay)
                if isEditable {
                    Button { rating = value } label: {
                        star.font(.title2).frame(minWidth: 44, minHeight: 44).contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                } else {
                    star
                }
            }
        }
        .dynamicTypeSize(...(isEditable ? DynamicTypeSize.accessibility5 : .accessibility2))   // five larger stars don't fit in a row
        .accessibilityElement()
        .accessibilityLabel("Оценка")
        .accessibilityValue("\(rating) от 5")
        .accessibilityAdjustableAction { direction in
            guard isEditable else { return }
            rating = min(5, max(1, rating + (direction == .increment ? 1 : -1)))
        }
    }
}

struct CodeTiles: View {
    let code: String
    @ScaledMetric(relativeTo: .title) private var height = 52.0

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<6, id: \.self) { index in
                Text(String(code.dropFirst(index).prefix(1)))
                    .font(.title.monospaced().bold())
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: 44)
                    .frame(height: height)
                    .background(.fill.tertiary, in: .rect(cornerRadius: 8))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel("Код")
        .accessibilityValue(code.map(String.init).joined(separator: " "))
    }
}

/// Tiles with an invisible text field on top, so the keyboard, paste and code autofill keep working.
struct CodeField: View {
    @Binding var code: String
    var digitsOnly = false
    @FocusState private var isFocused: Bool

    var body: some View {
        CodeTiles(code: code)
            .accessibilityHidden(true)
            .overlay {
                TextField("", text: $code)
                    .accessibilityLabel("Код")
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(digitsOnly ? .numberPad : .asciiCapable)
                    .focused($isFocused)
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .frame(maxHeight: .infinity)
            }
            .onAppear { isFocused = true }
            .onChange(of: code) { _, new in
                let clean = String(new.uppercased().filter { $0.isNumber || ($0.isLetter && !digitsOnly) }.prefix(6))
                if clean != new { code = clean }
                if clean.count == 6 { isFocused = false }
            }
    }
}

// MARK: Advice

struct AdviceRow: View {
    let item: AdviceItem
    let detail: String
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 12) {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isDone ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.text).foregroundStyle(item.isDone ? Color.secondaryText : .primary)
                    Text(detail).font(.subheadline).foregroundStyle(.secondaryText)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(item.isDone ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: item.isDone)
    }
}

// MARK: Ads

/// Placeholder for an AdMob native ad. The "Реклама" label and AdChoices are required by Google.
struct AdCard: View {
    let number: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Реклама")
                    .font(.caption2.bold())
                    .foregroundStyle(Color(white: 1))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(white: 0.38), in: .rect(cornerRadius: 4))
                Spacer()
                Label("AdChoices", systemImage: "info.circle")
                    .labelIconToTitleSpacing(4)
                    .font(.caption2)
                    .foregroundStyle(.secondaryText)
            }
            HStack(alignment: .top, spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.fill.tertiary)
                    .frame(width: 52, height: 52)
                    .overlay { Text("ИКОНА").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondaryText) }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Тестова native реклама \(number)").font(.headline)
                    Text("Заглавие, текст и бутон от рекламодателя.").font(.subheadline).foregroundStyle(.secondaryText)
                }
            }
            Button("Бутон на рекламата") { }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .buttonSizing(.flexible)
                .font(.subheadline.weight(.semibold))
                .tint(.primary)
        }
        .padding(.vertical, 4)
    }
}

/// A list section with an ad. The first ad on a screen also offers to remove them.
struct AdSection: View {
    let number: Int
    @Environment(AppCoordinator.self) private var app
    @Environment(PlayerCoordinator.self) private var coordinator

    var body: some View {
        if !app.isAdFree {
            Section {
                AdCard(number: number)
            } footer: {
                if number == 1 {
                    Button("Махни рекламите — от €1,99 на месец", systemImage: "sparkles") { coordinator.sheet = .paywall }
                        .font(.subheadline)
                        .frame(minHeight: 44)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var rating = 4
    List {
        PersonHero(name: "Николай Стоянов", sports: [.tennis, .padel], subtitle: "ТК Лекс · София")
        PersonRow(name: "Мария Петрова", sports: [.tennis, .padel], text: "пн, 7 дек")
        RatingStars(rating: $rating)
        CodeTiles(code: "K7P4QX")
        AdCard(number: 1)
        ErrorLine(text: "Трябва да остане поне един спорт.")
    }
}
