import Foundation
import Observation

@Observable
final class EmailAuthViewModel {
    enum Mode: Hashable { case login, register }

    var mode: Mode
    let role: Role
    var name = ""
    var email = ""
    var password = ""
    var newPassword = ""
    var confirmation = ""
    /// Required only for coaches.
    var city = ""
    /// Asked only from coaches. Players can add it later in the profile.
    var phone = ""
    private(set) var sports: Set<Sport> = []

    init(mode: Mode, role: Role) {
        self.mode = mode
        self.role = role
    }

    func toggle(_ sport: Sport) { sports.formSymmetricDifference([sport]) }

    var passwordsDiffer: Bool { !confirmation.isEmpty && newPassword != confirmation }

    /// Without the spaces that the keyboard adds after a suggestion.
    var newAccount: NewAccount {
        NewAccount(
            name: name.trimmingCharacters(in: .whitespaces), email: email.trimmingCharacters(in: .whitespaces),
            city: city.trimmingCharacters(in: .whitespaces), phone: phone.trimmingCharacters(in: .whitespaces)
        )
    }

    /// What is still missing, or nil when the form can be sent.
    var hint: String? {
        switch mode {
        case .login:
            if !email.isValidEmail { return String(localized: "Въведи имейл и парола.") }
            if password.isEmpty { return String(localized: "Въведи паролата.") }
        case .register:
            if newAccount.name?.isEmpty != false { return String(localized: "Въведи име и фамилия.") }
            if !email.isValidEmail { return String(localized: "Въведи имейл.") }
            if let hint = PasswordRules.hint(newPassword, confirmation: confirmation) { return hint }
            if role == .coach && newAccount.city.isEmpty { return String(localized: "Въведи град.") }
            if !PhoneRules.isValid(phone, for: role) { return String(localized: "Въведи телефон.") }
            if sports.isEmpty { return String(localized: "Избери поне един спорт.") }
        }
        return nil
    }
}

/// Same rules for registration and for a new password.
nonisolated enum PasswordRules {
    static func hint(_ password: String, confirmation: String) -> String? {
        if password.count < 8 { return String(localized: "Паролата трябва да е поне 8 символа.") }
        if confirmation.isEmpty { return String(localized: "Потвърди паролата.") }
        if password != confirmation { return String(localized: "Паролите не съвпадат.") }
        return nil
    }
}

extension String {
    nonisolated var isValidEmail: Bool {
        trimmingCharacters(in: .whitespaces).wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]+/) != nil
    }
}
