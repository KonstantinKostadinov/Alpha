import ImageIO
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Photo, name and phone, for both roles. Players also have their city here, coaches in the public profile. The system photo picker needs no permission.
struct EditAccountView: View {
    let role: Role
    let email: String
    /// Name, phone, city and photo.
    let save: (String, String, String, Data?) -> Void
    @State private var name: String
    @State private var phone: String
    @State private var city: String
    @State private var photo: Data?
    @State private var pickedItem: PhotosPickerItem?
    @State private var photoFailed = false
    private let original: (name: String, phone: String, city: String, photo: Data?)

    init(
        role: Role, name: String, email: String, phone: String, city: String = "", photo: Data?,
        save: @escaping (String, String, String, Data?) -> Void
    ) {
        self.role = role
        self.email = email
        self.save = save
        original = (name, phone, city, photo)
        _name = State(initialValue: name)
        _phone = State(initialValue: phone)
        _city = State(initialValue: city)
        _photo = State(initialValue: photo)
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }
    private var trimmedPhone: String { phone.trimmingCharacters(in: .whitespaces) }
    private var trimmedCity: String { city.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 12) {
                        Avatar(name: trimmedName.isEmpty ? original.name : trimmedName, photo: photo, size: 96)
                        PhotosPicker(photo == nil ? "Добави снимка" : "Смени снимката", selection: $pickedItem, matching: .images)
                            .buttonStyle(.borderless)
                            .frame(minHeight: 44)
                        if photo != nil {
                            Button("Премахни снимката") { withAnimation { photo = nil } }
                                .buttonStyle(.borderless)
                                .foregroundStyle(.danger)
                                .frame(minHeight: 44)
                        }
                        if photoFailed { ErrorLine(text: "Снимката не се зареди. Избери друга.") }
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                Section {
                    TextField("Име и фамилия", text: $name).textContentType(.name).textInputAutocapitalization(.words).submitLabel(.done)
                } header: { SectionHeader("Име") }
                if role == .player { CitySection(city: $city, role: role) }
                PhoneSection(phone: $phone, role: role)
                Section { LabeledContent("Имейл", value: email) } footer: {
                    SectionFooter("Имейлът е за вход и не се сменя оттук.")
                }
            }
            .navigationTitle("Редакция на профила")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(
                confirm: "Запази", isDisabled: trimmedName.isEmpty || !PhoneRules.isValid(phone, for: role),
                hasChanges: (trimmedName, trimmedPhone, trimmedCity, photo) != original
            ) { save(trimmedName, trimmedPhone, trimmedCity, photo) }
        }
        .task(id: pickedItem) {
            guard let pickedItem else { return }
            let data = try? await pickedItem.loadTransferable(type: Data.self)
            let thumbnail = if let data { await PhotoResizer.thumbnail(from: data) } else { Data?.none }
            guard !Task.isCancelled else { return }
            photoFailed = thumbnail == nil
            if let thumbnail { photo = thumbnail }
        }
    }
}

nonisolated enum PhotoResizer {
    /// Decoding a camera photo takes long enough to drop frames, so it runs off the main actor.
    @concurrent static func thumbnail(from data: Data, pixels: Int = 400) async -> Data? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: pixels,
        ]
        let output = NSMutableData()
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination) ? output as Data : nil
    }
}

#Preview { EditAccountView(role: .player, name: "Мария Петрова", email: "maria@example.com", phone: "", photo: nil) { _, _, _, _ in } }
