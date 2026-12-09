import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case turkish = "tr"
    case english = "en"
    case russian = "ru"

    var id: String { rawValue }

    var locale: Locale {
        switch self {
        case .system:
            return Locale.current
        case .turkish:
            return Locale(identifier: "tr")
        case .english:
            return Locale(identifier: "en")
        case .russian:
            return Locale(identifier: "ru")
        }
    }

    /// The name of the language written in that language, so the picker is
    /// readable no matter which language is currently active.
    var nativeName: String {
        switch self {
        case .system:
            return ""
        case .turkish:
            return "Türkçe"
        case .english:
            return "English"
        case .russian:
            return "Русский"
        }
    }
}

final class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    private static let defaultsKey = "corew.language"

    @Published var language: AppLanguage {
        didSet {
            guard oldValue != language else { return }
            UserDefaults.standard.set(language.rawValue, forKey: Self.defaultsKey)
        }
    }

    init(language: AppLanguage? = nil) {
        if let language {
            self.language = language
        } else {
            let raw = UserDefaults.standard.string(forKey: Self.defaultsKey)
            self.language = raw.flatMap(AppLanguage.init(rawValue:)) ?? .system
        }
    }

    /// The concrete language used for plural rules, dates and formatting.
    var resolved: AppLanguage {
        guard language == .system else { return language }

        let code = Locale.preferredLanguages.first?
            .split(separator: "-")
            .first?
            .lowercased() ?? "en"

        switch code {
        case "tr":
            return .turkish
        case "ru":
            return .russian
        default:
            return .english
        }
    }

    var locale: Locale {
        resolved.locale
    }

    var bundle: Bundle {
        let active: AppLanguage = (language == .system) ? resolved : language
        guard let path = Bundle.main.path(forResource: active.rawValue, ofType: "lproj"),
              let localized = Bundle(path: path) else {
            return .main
        }
        return localized
    }

    func t(_ key: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: bundle, value: key, comment: "")
    }

    func f(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: t(key), locale: locale, arguments: arguments)
    }

    func displayName(for language: AppLanguage) -> String {
        switch language {
        case .system:
            return t("settings.language.system")
        case .turkish, .english, .russian:
            return language.nativeName
        }
    }

    // MARK: - Plural-aware counts

    func count(_ key: String, _ n: Int) -> String {
        f("count.\(key).\(pluralForm(for: n))", n)
    }

    func songs(_ n: Int) -> String { count("songs", n) }
    func albums(_ n: Int) -> String { count("albums", n) }
    func artists(_ n: Int) -> String { count("artists", n) }
    func playlists(_ n: Int) -> String { count("playlists", n) }
    func results(_ n: Int) -> String { count("results", n) }

    private func pluralForm(for n: Int) -> String {
        let value = abs(n)

        switch resolved {
        case .russian:
            let mod100 = value % 100
            let mod10 = value % 10
            if mod100 >= 11 && mod100 <= 14 { return "many" }
            if mod10 == 1 { return "one" }
            if mod10 >= 2 && mod10 <= 4 { return "few" }
            return "many"
        case .english:
            return value == 1 ? "one" : "many"
        case .turkish, .system:
            return "many"
        }
    }
}
