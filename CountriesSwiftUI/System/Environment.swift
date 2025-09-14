//
//  Environment.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import Foundation

// MARK: - Environment Enum

enum Environment: String, CaseIterable {
    case development = "Development"
    case sandbox = "Sandbox"
    case production = "Production"
    
    var displayName: String { rawValue }
    
    var identifier: String {
        switch self {
        case .development:
            return "dev"
        case .sandbox:
            return "sandbox"
        case .production:
            return "prod"
        }
    }
    
    var bundleIdentifier: String {
        let baseBundleId = "com.example.CountriesSwiftUI"
        switch self {
        case .development:
            return "\(baseBundleId).dev"
        case .sandbox:
            return "\(baseBundleId).sandbox"
        case .production:
            return baseBundleId
        }
    }
    
    var apiBaseURL: String {
        switch self {
        case .development:
            return "https://dev-api.countries.com/v2"
        case .sandbox:
            return "https://sandbox-api.countries.com/v2"
        case .production:
            return "https://restcountries.com/v2"
        }
    }
    
    var firebaseConfigFile: String {
        switch self {
        case .development:
            return "GoogleService-Info-Dev.plist"
        case .sandbox:
            return "GoogleService-Info-Sandbox.plist"
        case .production:
            return "GoogleService-Info.plist"
        }
    }
    
    var analyticsEnabled: Bool {
        switch self {
        case .development:
            return true // Enable for debugging
        case .sandbox:
            return true // Enable for testing
        case .production:
            return true // Enable for production
        }
    }
    
    var crashlyticsEnabled: Bool {
        switch self {
        case .development:
            return false // Disable for dev to avoid noise
        case .sandbox:
            return true // Enable for testing
        case .production:
            return true // Enable for production
        }
    }
    
    var loggingLevel: LogLevel {
        switch self {
        case .development:
            return .debug
        case .sandbox:
            return .info
        case .production:
            return .error
        }
    }
    
    var debugFeaturesEnabled: Bool {
        switch self {
        case .development:
            return true
        case .sandbox:
            return true
        case .production:
            return false
        }
    }
    
    var mockDataEnabled: Bool {
        switch self {
        case .development:
            return true
        case .sandbox:
            return false
        case .production:
            return false
        }
    }
    
    var networkTimeout: TimeInterval {
        switch self {
        case .development:
            return 30.0 // Longer timeout for debugging
        case .sandbox:
            return 15.0
        case .production:
            return 10.0
        }
    }
    
    var cacheExpirationTime: TimeInterval {
        switch self {
        case .development:
            return 60 * 5 // 5 minutes
        case .sandbox:
            return 60 * 30 // 30 minutes
        case .production:
            return 60 * 60 * 24 // 24 hours
        }
    }
}

// MARK: - Log Level

enum LogLevel: Int, CaseIterable {
    case debug = 0
    case info = 1
    case warning = 2
    case error = 3
    
    var displayName: String {
        switch self {
        case .debug: return "DEBUG"
        case .info: return "INFO"
        case .warning: return "WARNING"
        case .error: return "ERROR"
        }
    }
}

// MARK: - Environment Detection

extension Environment {
    
    static var current: Environment {
        #if DEV
        return .development
        #elseif SANDBOX
        return .sandbox
        #elseif PROD
        return .production
        #else
        // Fallback based on bundle identifier
        return detectFromBundleIdentifier()
        #endif
    }
    
    private static func detectFromBundleIdentifier() -> Environment {
        let bundleId = Bundle.main.bundleIdentifier ?? ""
        
        if bundleId.contains(".dev") {
            return .development
        } else if bundleId.contains(".sandbox") {
            return .sandbox
        } else {
            return .production
        }
    }
    
    static func isDebugBuild() -> Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    static func isTestFlight() -> Bool {
        return Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
    }
    
    static func isAppStore() -> Bool {
        return !isDebugBuild() && !isTestFlight()
    }
}
