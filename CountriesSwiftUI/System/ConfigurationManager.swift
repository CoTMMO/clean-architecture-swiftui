//
//  ConfigurationManager.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import Foundation
import Combine

// MARK: - Configuration Manager

class ConfigurationManager: ObservableObject {
    static let shared = ConfigurationManager()
    
    @Published var environment: Environment
    @Published var isDebugMode: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let environmentKey = "selected_environment"
    
    private init() {
        self.environment = Self.loadEnvironment()
        self.isDebugMode = Environment.isDebugBuild()
        
        setupLogging()
        setupFirebase()
    }
    
    // MARK: - Environment Management
    
    func switchEnvironment(to newEnvironment: Environment) {
        guard isDebugMode else { return }
        
        environment = newEnvironment
        saveEnvironment(newEnvironment)
        
        // Notify about environment change
        NotificationCenter.default.post(
            name: .environmentDidChange,
            object: nil,
            userInfo: ["environment": newEnvironment]
        )
    }
    
    func resetToDefaultEnvironment() {
        let defaultEnv = Environment.current
        switchEnvironment(to: defaultEnv)
    }
    
    // MARK: - Configuration Access
    
    var apiConfiguration: APIConfiguration {
        return APIConfiguration(
            baseURL: environment.apiBaseURL,
            timeout: environment.networkTimeout,
            cacheExpiration: environment.cacheExpirationTime
        )
    }
    
    var firebaseConfiguration: FirebaseConfiguration {
        return FirebaseConfiguration(
            configFile: environment.firebaseConfigFile,
            analyticsEnabled: environment.analyticsEnabled,
            crashlyticsEnabled: environment.crashlyticsEnabled
        )
    }
    
    var debugConfiguration: DebugConfiguration {
        return DebugConfiguration(
            debugFeaturesEnabled: environment.debugFeaturesEnabled,
            mockDataEnabled: environment.mockDataEnabled,
            loggingLevel: environment.loggingLevel
        )
    }
    
    // MARK: - Private Methods
    
    private static func loadEnvironment() -> Environment {
        let userDefaults = UserDefaults.standard
        if let savedEnv = userDefaults.string(forKey: "selected_environment"),
           let environment = Environment(rawValue: savedEnv) {
            return environment
        }
        return Environment.current
    }
    
    private func saveEnvironment(_ environment: Environment) {
        userDefaults.set(environment.rawValue, forKey: environmentKey)
    }
    
    private func setupLogging() {
        Logger.shared.setLogLevel(environment.loggingLevel)
    }
    
    private func setupFirebase() {
        // Firebase setup will be handled in AppDelegate
        // This is just for configuration
    }
}

// MARK: - Configuration Structs

struct APIConfiguration {
    let baseURL: String
    let timeout: TimeInterval
    let cacheExpiration: TimeInterval
}

struct FirebaseConfiguration {
    let configFile: String
    let analyticsEnabled: Bool
    let crashlyticsEnabled: Bool
}

struct DebugConfiguration {
    let debugFeaturesEnabled: Bool
    let mockDataEnabled: Bool
    let loggingLevel: LogLevel
}

// MARK: - Notification Names

extension Notification.Name {
    static let environmentDidChange = Notification.Name("environmentDidChange")
}

// MARK: - Logger

class Logger {
    static let shared = Logger()
    
    private var currentLogLevel: LogLevel = .debug
    
    func setLogLevel(_ level: LogLevel) {
        currentLogLevel = level
    }
    
    func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(.debug, message: message, file: file, function: function, line: line)
    }
    
    func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(.info, message: message, file: file, function: function, line: line)
    }
    
    func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(.warning, message: message, file: file, function: function, line: line)
    }
    
    func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(.error, message: message, file: file, function: function, line: line)
    }
    
    private func log(_ level: LogLevel, message: String, file: String, function: String, line: Int) {
        guard level.rawValue >= currentLogLevel.rawValue else { return }
        
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let timestamp = DateFormatter.logFormatter.string(from: Date())
        
        let logMessage = "[\(timestamp)] [\(level.displayName)] [\(fileName):\(line)] \(function): \(message)"
        
        #if DEBUG
        print(logMessage)
        #else
        // In production, you might want to send logs to a remote service
        if level == .error {
            print(logMessage)
        }
        #endif
    }
}

// MARK: - Date Formatter Extension

extension DateFormatter {
    static let logFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter
    }()
}
