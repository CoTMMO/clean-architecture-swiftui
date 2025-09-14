//
//  Localization.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI

// MARK: - Supported Languages

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case vietnamese = "vi"
    case french = "fr"
    case japanese = "ja"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .vietnamese: return "Tiếng Việt"
        case .french: return "Français"
        case .japanese: return "日本語"
        }
    }
    
    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .vietnamese: return "🇻🇳"
        case .french: return "🇫🇷"
        case .japanese: return "🇯🇵"
        }
    }
    
    var locale: Locale {
        return Locale(identifier: rawValue)
    }
}

// MARK: - Localization Keys

enum LocalizationKey: String {
    // Common
    case loading = "common.loading"
    case error = "common.error"
    case retry = "common.retry"
    case cancel = "common.cancel"
    case done = "common.done"
    case save = "common.save"
    case delete = "common.delete"
    case edit = "common.edit"
    case search = "common.search"
    case settings = "common.settings"
    
    // Navigation
    case countries = "navigation.countries"
    case countryDetails = "navigation.country_details"
    
    // Countries List
    case countriesList = "countries.list"
    case noCountries = "countries.no_countries"
    case searchCountries = "countries.search"
    
    // Country Details
    case population = "country.population"
    case capital = "country.capital"
    case region = "country.region"
    case currencies = "country.currencies"
    case languages = "country.languages"
    case borders = "country.borders"
    
    // Settings
    case themeSettings = "settings.theme"
    case languageSettings = "settings.language"
    case notificationsSettings = "settings.notifications"
    case aboutSettings = "settings.about"
    
    // Theme
    case lightTheme = "theme.light"
    case darkTheme = "theme.dark"
    case systemTheme = "theme.system"
    
    // Permissions
    case pushNotifications = "permissions.push_notifications"
    case allowPush = "permissions.allow_push"
    case pushPermissionDescription = "permissions.push_description"
    
    // Errors
    case networkError = "error.network"
    case serverError = "error.server"
    case unknownError = "error.unknown"
    case noInternetConnection = "error.no_internet"
}

// MARK: - Localization Manager

class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()
    
    @Published var currentLanguage: AppLanguage {
        didSet {
            saveLanguage(currentLanguage)
            updateLocale()
        }
    }
    
    private let userDefaults = UserDefaults.standard
    private let languageKey = "selected_language"
    
    private init() {
        self.currentLanguage = Self.loadLanguage()
        updateLocale()
    }
    
    // MARK: - Language Management
    
    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
    }
    
    private func saveLanguage(_ language: AppLanguage) {
        userDefaults.set(language.rawValue, forKey: languageKey)
    }
    
    private static func loadLanguage() -> AppLanguage {
        let userDefaults = UserDefaults.standard
        if let savedLanguage = userDefaults.string(forKey: "selected_language"),
           let language = AppLanguage(rawValue: savedLanguage) {
            return language
        }
        return .english // Default language
    }
    
    private func updateLocale() {
        // Update app's locale for API calls and formatting
        Locale.current = currentLanguage.locale
    }
    
    // MARK: - Localization
    
    func localizedString(for key: LocalizationKey) -> String {
        return localizedString(for: key.rawValue)
    }
    
    func localizedString(for key: String) -> String {
        guard let path = Bundle.main.path(forResource: currentLanguage.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            // Fallback to English
            guard let englishPath = Bundle.main.path(forResource: "en", ofType: "lproj"),
                  let englishBundle = Bundle(path: englishPath) else {
                return key
            }
            return englishBundle.localizedString(forKey: key, value: nil, table: nil)
        }
        
        return bundle.localizedString(forKey: key, value: nil, table: nil)
    }
}

// MARK: - Localization Environment

struct LocalizationEnvironmentKey: EnvironmentKey {
    static let defaultValue: LocalizationManager = .shared
}

extension EnvironmentValues {
    var localization: LocalizationManager {
        get { self[LocalizationEnvironmentKey.self] }
        set { self[LocalizationEnvironmentKey.self] = newValue }
    }
}

// MARK: - Localization Extensions

extension String {
    var localized: String {
        return LocalizationManager.shared.localizedString(for: self)
    }
}

extension LocalizationKey {
    var localized: String {
        return LocalizationManager.shared.localizedString(for: self)
    }
}

// MARK: - Localization Helper

struct LocalizedText: View {
    let key: LocalizationKey
    @Environment(\.localization) private var localization
    
    var body: some View {
        Text(localization.localizedString(for: key))
    }
}

// MARK: - Preview Helper

#if DEBUG
extension LocalizationManager {
    static let preview: LocalizationManager = {
        let manager = LocalizationManager()
        manager.currentLanguage = .english
        return manager
    }()
}
#endif
