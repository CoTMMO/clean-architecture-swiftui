//
//  FirebaseAnalytics.swift
//  CountriesSwiftUI
//
//  Created by AI Assistant on 2024.
//  Copyright © 2024. All rights reserved.
//

import Foundation
import FirebaseAnalytics
import FirebasePerformance
import Combine

// MARK: - Firebase Tracker

class FirebaseTracker {
    static let shared = FirebaseTracker()
    
    private var apiTraces: [String: Trace] = [:]
    private var databaseTraces: [String: Trace] = [:]
    
    private init() {
        setupAnalytics()
    }
    
    private func setupAnalytics() {
        Analytics.setAnalyticsCollectionEnabled(true)
        Analytics.setUserProperty("ios", forName: "platform")
        Analytics.setUserProperty(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String, forName: "app_version")
    }
    
    // MARK: - Event Tracking
    
    func trackEvent(_ name: String, parameters: [String: Any]? = nil) {
        Analytics.logEvent(name, parameters: parameters)
        #if DEBUG
        print("📊 Firebase Event: \(name)")
        if let params = parameters {
            print("📊 Parameters: \(params)")
        }
        #endif
    }
    
    // MARK: - Performance Tracking
    
    func startAPITrace(endpoint: String) -> String {
        let traceId = UUID().uuidString
        let trace = Performance.startTrace(name: "api_\(endpoint)")
        trace.start()
        apiTraces[traceId] = trace
        
        trackEvent("api_call_started", parameters: ["endpoint": endpoint])
        return traceId
    }
    
    func stopAPITrace(traceId: String, success: Bool, responseTime: TimeInterval? = nil) {
        guard let trace = apiTraces[traceId] else { return }
        
        if let responseTime = responseTime {
            trace.setMetric("response_time_ms", value: Int(responseTime * 1000))
        }
        
        trace.stop()
        apiTraces.removeValue(forKey: traceId)
        
        let eventName = success ? "api_call_completed" : "api_call_failed"
        var params: [String: Any] = [:]
        if let responseTime = responseTime {
            params["response_time"] = responseTime
        }
        trackEvent(eventName, parameters: params)
    }
    
    func startDatabaseTrace(operation: String) -> String {
        let traceId = UUID().uuidString
        let trace = Performance.startTrace(name: "database_\(operation)")
        trace.start()
        databaseTraces[traceId] = trace
        return traceId
    }
    
    func stopDatabaseTrace(traceId: String, queryTime: TimeInterval, resultCount: Int) {
        guard let trace = databaseTraces[traceId] else { return }
        
        trace.setMetric("query_time_ms", value: Int(queryTime * 1000))
        trace.setMetric("result_count", value: resultCount)
        trace.stop()
        databaseTraces.removeValue(forKey: traceId)
        
        trackEvent("database_query", parameters: [
            "operation": "query",
            "query_time": queryTime,
            "result_count": resultCount
        ])
    }
    
    // MARK: - Screen Tracking
    
    func trackScreenView(_ screenName: String) {
        Analytics.logEvent(AnalyticsEventSelectContent, parameters: [
            AnalyticsParameterItemID: screenName,
            AnalyticsParameterContentType: "screen"
        ])
        trackEvent("screen_view", parameters: ["screen_name": screenName])
    }
    
    // MARK: - Error Tracking
    
    func trackError(_ error: Error, context: String? = nil) {
        var params: [String: Any] = ["error_message": error.localizedDescription]
        if let context = context {
            params["context"] = context
        }
        if let nsError = error as NSError? {
            params["error_code"] = nsError.code
        }
        trackEvent("error_occurred", parameters: params)
    }
    
    // MARK: - Business Events
    
    func trackSearch(query: String, resultCount: Int) {
        trackEvent("search_performed", parameters: [
            "search_query": query,
            "result_count": resultCount
        ])
    }
    
    func trackCountryView(country: Country) {
        trackEvent("country_details_viewed", parameters: [
            "country_code": country.alpha3Code,
            "country_name": country.name
        ])
    }
    
    func trackPushPermissionRequested() {
        trackEvent("push_permission_requested")
    }
    
    func trackPushPermissionResult(granted: Bool) {
        let eventName = granted ? "push_permission_granted" : "push_permission_denied"
        trackEvent(eventName)
    }
    
    func trackTabSelection(tab: Tab) {
        trackEvent("tab_selected", parameters: [
            "tab_name": tab.rawValue,
            "tab_icon": tab.iconName
        ])
    }
}
