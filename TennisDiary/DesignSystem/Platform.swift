import SwiftUI
import UIKit

/// The only file that uses UIKit. Replace it when adding another platform.
enum Platform {
    static func copy(_ text: String) {
        UIPasteboard.general.string = text
    }

    static func image(from data: Data) -> Image? {
        UIImage(data: data).map(Image.init(uiImage:))
    }

    /// The app's page in Settings. iOS changes the language there and restarts the app in it,
    /// so system texts such as the date picker and the search field change too.
    static let settingsURL = URL(string: UIApplication.openSettingsURLString)!
    static let notificationSettingsURL = URL(string: UIApplication.openNotificationSettingsURLString)!
}
