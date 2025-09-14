//
//  Settings.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI
import Combine

struct Settings: View {
    
    @ObservedObject private(set) var viewModel: ViewModel
    @Environment(\.locale) private var locale: Locale
    @Environment(\.theme) private var theme: Theme
    @Environment(\.localization) private var localization: LocalizationManager
    
    var body: some View {
        NavigationView {
            List {
                // Theme Section
                Section(header: LocalizedText(key: .themeSettings)) {
                    ForEach(ThemeType.allCases) { themeType in
                        HStack {
                            Image(systemName: themeType.iconName)
                                .foregroundColor(theme.colors.primary)
                                .frame(width: 24, height: 24)
                            
                            Text(themeType.displayName)
                                .font(.body)
                            
                            Spacer()
                            
                            if viewModel.selectedThemeType == themeType {
                                Image(systemName: "checkmark")
                                    .foregroundColor(theme.colors.primary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.selectTheme(themeType)
                        }
                    }
                }
                
                // Language Section
                Section(header: LocalizedText(key: .languageSettings)) {
                    ForEach(AppLanguage.allCases) { language in
                        HStack {
                            Text(language.flag)
                                .font(.title2)
                            
                            Text(language.displayName)
                                .font(.body)
                            
                            Spacer()
                            
                            if viewModel.selectedLanguage == language {
                                Image(systemName: "checkmark")
                                    .foregroundColor(theme.colors.primary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.selectLanguage(language)
                        }
                    }
                }
                
                // Push Notifications Section
                Section(header: LocalizedText(key: .notificationsSettings)) {
                    HStack {
                        Image(systemName: "bell")
                            .foregroundColor(theme.colors.primary)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading) {
                            LocalizedText(key: .pushNotifications)
                                .font(.headline)
                            LocalizedText(key: .pushPermissionDescription)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if viewModel.canRequestPushPermission {
                            Button("Allow") {
                                viewModel.requestPushPermission()
                            }
                            .buttonStyle(.borderedProminent)
                        } else {
                            Text(viewModel.pushPermissionStatus)
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // App Information Section
                Section(header: Text("About")) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading) {
                            Text("App Version")
                                .font(.headline)
                            Text("1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Image(systemName: "globe")
                            .foregroundColor(.blue)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Countries Data")
                                .font(.headline)
                            Text("Powered by REST Countries API")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
                
                // Cache Management Section
                Section(header: Text("Data")) {
                    HStack {
                        Image(systemName: "externaldrive")
                            .foregroundColor(.orange)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Clear Cache")
                                .font(.headline)
                            Text("Remove cached countries data")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button("Clear") {
                            viewModel.clearCache()
                        }
                        .buttonStyle(.bordered)
                        .foregroundColor(.red)
                    }
                    .padding(.vertical, 4)
                }
                
                // Analytics Section
                Section(header: Text("Privacy")) {
                    HStack {
                        Image(systemName: "chart.bar")
                            .foregroundColor(.green)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading) {
                            Text("Analytics")
                                .font(.headline)
                            Text("Help improve the app")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $viewModel.analyticsEnabled)
                            .labelsHidden()
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                FirebaseTracker.shared.trackScreenView("settings")
            }
        }
    }
}

// MARK: - ViewModel

extension Settings {
    class ViewModel: ObservableObject {
        
        @Published var canRequestPushPermission: Bool = false
        @Published var pushPermissionStatus: String = "Unknown"
        @Published var analyticsEnabled: Bool = true
        @Published var selectedThemeType: ThemeType
        @Published var selectedLanguage: AppLanguage
        
        let container: DIContainer
        private let themeManager = ThemeManager.shared
        private let localizationManager = LocalizationManager.shared
        private var cancelBag = CancelBag()
        
        init(container: DIContainer) {
            self.container = container
            let appState = container.appState
            
            _selectedThemeType = .init(initialValue: appState.value.preferences.themeType)
            _selectedLanguage = .init(initialValue: appState.value.preferences.language)
            
            // Subscribe to permission changes
            cancelBag.collect {
                container.appState.updates(for: AppState.permissionKeyPath(for: .pushNotifications))
                    .map { $0 == .notRequested || $0 == .denied }
                    .weakAssign(to: \.canRequestPushPermission, on: self)
                
                container.appState.map(\.permissions.push)
                    .removeDuplicates()
                    .map { [weak self] status in
                        self?.permissionStatusText(status) ?? "Unknown"
                    }
                    .weakAssign(to: \.pushPermissionStatus, on: self)
                
                container.appState.map(\.preferences.themeType)
                    .removeDuplicates()
                    .weakAssign(to: \.selectedThemeType, on: self)
                
                container.appState.map(\.preferences.language)
                    .removeDuplicates()
                    .weakAssign(to: \.selectedLanguage, on: self)
            }
        }
        
        func requestPushPermission() {
            FirebaseTracker.shared.trackPushPermissionRequested()
            container.services.userPermissionsService
                .request(permission: .pushNotifications)
        }
        
        func selectTheme(_ themeType: ThemeType) {
            container.appState[\.preferences.themeType] = themeType
            themeManager.setThemeType(themeType)
        }
        
        func selectLanguage(_ language: AppLanguage) {
            container.appState[\.preferences.language] = language
            localizationManager.setLanguage(language)
        }
        
        func clearCache() {
            // Clear Core Data cache
            container.services.countriesService.refreshCountriesList()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            print("Failed to clear cache: \(error)")
                        } else {
                            print("Cache cleared successfully")
                        }
                    },
                    receiveValue: { _ in
                        print("Cache refresh completed")
                    }
                )
                .store(in: cancelBag)
        }
        
        private func permissionStatusText(_ status: Permission.Status) -> String {
            switch status {
            case .granted:
                return "Enabled"
            case .denied:
                return "Disabled"
            case .notRequested:
                return "Not Requested"
            case .unknown:
                return "Unknown"
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct Settings_Previews: PreviewProvider {
    static var previews: some View {
        Settings(viewModel: .init(container: .preview))
    }
}
#endif
