//
//  AppDelegate.swift
//  CountriesSwiftUI
//
//  Created by Alexey Naumov on 23.10.2019.
//  Copyright © 2019 Alexey Naumov. All rights reserved.
//

import UIKit
import Combine
import Firebase

typealias NotificationPayload = [AnyHashable: Any]
typealias FetchCompletion = (UIBackgroundFetchResult) -> Void

@UIApplicationMain
final class AppDelegate: UIResponder, UIApplicationDelegate {
    
    lazy var systemEventsHandler: SystemEventsHandler? = {
        self.systemEventsHandler(UIApplication.shared)
    }()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions
        launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Initialize configuration manager first
        let configManager = ConfigurationManager.shared
        Logger.shared.info("App launching for environment: \(configManager.environment.displayName)")
        
        // Configure Firebase based on environment
        configureFirebase(for: configManager)
        
        // Track app launch
        FirebaseTracker.shared.trackEvent("app_launched", parameters: [
            "environment": configManager.environment.identifier,
            "bundle_id": Bundle.main.bundleIdentifier ?? "unknown"
        ])
        
        return true
    }
    
    private func configureFirebase(for configManager: ConfigurationManager) {
        let firebaseConfig = configManager.firebaseConfiguration
        
        // Load Firebase config file based on environment
        if let path = Bundle.main.path(forResource: firebaseConfig.configFile.components(separatedBy: ".").first, ofType: "plist") {
            let options = FirebaseOptions(contentsOfFile: path)
            if let options = options {
                FirebaseApp.configure(options: options)
                Logger.shared.info("Firebase configured with file: \(firebaseConfig.configFile)")
            } else {
                Logger.shared.error("Failed to load Firebase config file: \(firebaseConfig.configFile)")
                FirebaseApp.configure() // Fallback to default
            }
        } else {
            Logger.shared.warning("Firebase config file not found: \(firebaseConfig.configFile), using default")
            FirebaseApp.configure() // Fallback to default
        }
        
        // Configure Firebase services based on environment
        if firebaseConfig.analyticsEnabled {
            Analytics.setAnalyticsCollectionEnabled(true)
            Logger.shared.info("Firebase Analytics enabled")
        } else {
            Analytics.setAnalyticsCollectionEnabled(false)
            Logger.shared.info("Firebase Analytics disabled")
        }
        
        if firebaseConfig.crashlyticsEnabled {
            // Crashlytics is automatically enabled when Firebase is configured
            Logger.shared.info("Firebase Crashlytics enabled")
        } else {
            Logger.shared.info("Firebase Crashlytics disabled")
        }
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        systemEventsHandler?.handlePushRegistration(result: .success(deviceToken))
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        systemEventsHandler?.handlePushRegistration(result: .failure(error))
    }
    
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: NotificationPayload,
                     fetchCompletionHandler completionHandler: @escaping FetchCompletion) {
        systemEventsHandler?
            .appDidReceiveRemoteNotification(payload: userInfo, fetchCompletion: completionHandler)
    }
    
    private func systemEventsHandler(_ application: UIApplication) -> SystemEventsHandler? {
        return sceneDelegate(application)?.systemEventsHandler
    }
    
    private func sceneDelegate(_ application: UIApplication) -> SceneDelegate? {
        return application.windows
            .compactMap({ $0.windowScene?.delegate as? SceneDelegate })
            .first
    }
}
