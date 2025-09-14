//
//  DebugOverlay.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI

// MARK: - Debug Overlay

struct DebugOverlay: View {
    
    @ObservedObject private var configManager = ConfigurationManager.shared
    @State private var isVisible = false
    @State private var showEnvironmentSelector = false
    
    var body: some View {
        VStack {
            if isVisible {
                debugPanel
            }
            
            Spacer()
            
            HStack {
                Spacer()
                
                Button(action: { isVisible.toggle() }) {
                    Image(systemName: "ladybug.fill")
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.blue)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showEnvironmentSelector) {
            EnvironmentSelectorView()
        }
    }
    
    private var debugPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("🐛 Debug Info")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("✕") {
                    isVisible = false
                }
                .foregroundColor(.white)
            }
            
            Divider()
                .background(Color.white)
            
            // Environment Info
            VStack(alignment: .leading, spacing: 4) {
                Text("Environment: \(configManager.environment.displayName)")
                    .font(.caption)
                    .foregroundColor(.white)
                
                Text("Bundle ID: \(Bundle.main.bundleIdentifier ?? "Unknown")")
                    .font(.caption)
                    .foregroundColor(.white)
                
                Text("API URL: \(configManager.environment.apiBaseURL)")
                    .font(.caption)
                    .foregroundColor(.white)
                
                Text("Build: \(Environment.isDebugBuild() ? "Debug" : "Release")")
                    .font(.caption)
                    .foregroundColor(.white)
                
                Text("TestFlight: \(Environment.isTestFlight() ? "Yes" : "No")")
                    .font(.caption)
                    .foregroundColor(.white)
            }
            
            Divider()
                .background(Color.white)
            
            // Actions
            VStack(spacing: 8) {
                if configManager.isDebugMode {
                    Button("Switch Environment") {
                        showEnvironmentSelector = true
                    }
                    .buttonStyle(DebugButtonStyle())
                
                    Button("Reset to Default") {
                        configManager.resetToDefaultEnvironment()
                    }
                    .buttonStyle(DebugButtonStyle())
                }
                
                Button("Clear Cache") {
                    clearCache()
                }
                .buttonStyle(DebugButtonStyle())
                
                Button("Show Logs") {
                    showLogs()
                }
                .buttonStyle(DebugButtonStyle())
            }
        }
        .padding()
        .background(Color.black.opacity(0.8))
        .cornerRadius(12)
        .padding()
    }
    
    private func clearCache() {
        // Clear UserDefaults
        UserDefaults.standard.removeObject(forKey: "selected_environment")
        
        // Clear Core Data
        // This would typically be handled by the CountriesService
        
        Logger.shared.info("Cache cleared")
    }
    
    private func showLogs() {
        Logger.shared.info("Debug overlay - Show logs requested")
        // In a real app, you might show a log viewer
    }
}

// MARK: - Environment Selector

struct EnvironmentSelectorView: View {
    
    @ObservedObject private var configManager = ConfigurationManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Select Environment")) {
                    ForEach(Environment.allCases, id: \.self) { environment in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(environment.displayName)
                                    .font(.headline)
                                
                                Text(environment.apiBaseURL)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if configManager.environment == environment {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            configManager.switchEnvironment(to: environment)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
                
                Section(header: Text("Environment Info")) {
                    InfoRow(title: "Current", value: configManager.environment.displayName)
                    InfoRow(title: "Bundle ID", value: configManager.environment.bundleIdentifier)
                    InfoRow(title: "API URL", value: configManager.environment.apiBaseURL)
                    InfoRow(title: "Analytics", value: configManager.environment.analyticsEnabled ? "Enabled" : "Disabled")
                    InfoRow(title: "Crashlytics", value: configManager.environment.crashlyticsEnabled ? "Enabled" : "Disabled")
                    InfoRow(title: "Debug Features", value: configManager.environment.debugFeaturesEnabled ? "Enabled" : "Disabled")
                    InfoRow(title: "Mock Data", value: configManager.environment.mockDataEnabled ? "Enabled" : "Disabled")
                }
            }
            .navigationTitle("Environment Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Debug Button Style

struct DebugButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.blue)
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

// MARK: - Debug Overlay Modifier

struct DebugOverlayModifier: ViewModifier {
    func body(content: Content) -> some View {
        if ConfigurationManager.shared.environment.debugFeaturesEnabled {
            ZStack {
                content
                DebugOverlay()
            }
        } else {
            content
        }
    }
}

extension View {
    func debugOverlay() -> some View {
        modifier(DebugOverlayModifier())
    }
}

// MARK: - Preview

#if DEBUG
struct DebugOverlay_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            Text("Main Content")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.gray.opacity(0.3))
        }
        .debugOverlay()
    }
}
#endif
