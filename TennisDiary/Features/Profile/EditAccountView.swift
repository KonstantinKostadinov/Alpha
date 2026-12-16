import ImageIO
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Photo and name, for both roles. The system photo picker needs no permission.
struct EditAccountView: View {
    let email: String
    let save: (String, Data?) -> Void
    @State private var name: String
    @State private var photo: Data?
    @State private var pickedItem: PhotosPickerItem?
    @State private var photoFailed = false
    private let original: (name: String, photo: Data?)

    init(name: String, email: String, photo: Data?, save: @escaping (String, Data?) -> Void) {
        self.email = email
        self.save = save
        original = (name, photo)
        _name = State(initialValue: name)
        _photo = State(initialValue: photo)
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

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
                Section { LabeledContent("Имейл", value: email) } footer: {
                    SectionFooter("Имейлът е за вход и не се сменя оттук.")
                }
            }
            .navigationTitle("Редакция на профила")
            .navigationBarTitleDisplayMode(.inline)
            .sheetToolbar(
                confirm: "Запази", isDisabled: trimmedName.isEmpty, hasChanges: trimmedName != original.name || photo != original.photo
            ) { save(trimmedName, photo) }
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

#Preview { EditAccountView(name: "Мария Петрова", email: "maria@example.com", photo: nil) { _, _ in } }
