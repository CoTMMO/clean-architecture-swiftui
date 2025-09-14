package com.countriesflow.android.analytics

import android.content.Context
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.analytics.ktx.analytics
import com.google.firebase.analytics.ktx.logEvent
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.google.firebase.perf.FirebasePerformance
import com.google.firebase.perf.metrics.Trace
import com.google.firebase.ktx.Firebase
import javax.inject.Inject
import javax.inject.Singleton

// MARK: - Firebase Tracker

@Singleton
class FirebaseTracker @Inject constructor(
    private val context: Context
) {
    
    private val firebaseAnalytics: FirebaseAnalytics = Firebase.analytics
    private val firebasePerformance: FirebasePerformance = FirebasePerformance.getInstance()
    private val crashlytics: FirebaseCrashlytics = FirebaseCrashlytics.getInstance()
    
    private val apiTraces: MutableMap<String, Trace> = mutableMapOf()
    private val databaseTraces: MutableMap<String, Trace> = mutableMapOf()
    
    init {
        setupAnalytics()
    }
    
    private fun setupAnalytics() {
        firebaseAnalytics.setAnalyticsCollectionEnabled(true)
        firebaseAnalytics.setUserProperty("android", "platform")
        firebaseAnalytics.setUserProperty(
            context.packageManager.getPackageInfo(context.packageName, 0).versionName,
            "app_version"
        )
    }
    
    // MARK: - Event Tracking
    
    fun trackEvent(name: String, parameters: Map<String, Any>? = null) {
        firebaseAnalytics.logEvent(name) {
            parameters?.forEach { (key, value) ->
                param(key, value.toString())
            }
        }
        
        android.util.Log.d("FirebaseTracker", "Event: $name")
        parameters?.forEach { (key, value) ->
            android.util.Log.d("FirebaseTracker", "Parameter: $key = $value")
        }
    }
    
    // MARK: - Performance Tracking
    
    fun startAPITrace(endpoint: String): String {
        val traceId = java.util.UUID.randomUUID().toString()
        val trace = firebasePerformance.newTrace("api_$endpoint")
        trace.start()
        apiTraces[traceId] = trace
        
        trackEvent("api_call_started", mapOf("endpoint" to endpoint))
        return traceId
    }
    
    fun stopAPITrace(traceId: String, success: Boolean, responseTime: Long? = null) {
        val trace = apiTraces[traceId] ?: return
        
        responseTime?.let { time ->
            trace.putMetric("response_time_ms", time)
        }
        
        trace.stop()
        apiTraces.remove(traceId)
        
        val eventName = if (success) "api_call_completed" else "api_call_failed"
        val params = responseTime?.let { time -> mapOf("response_time" to time) }
        trackEvent(eventName, params)
    }
    
    fun startDatabaseTrace(operation: String): String {
        val traceId = java.util.UUID.randomUUID().toString()
        val trace = firebasePerformance.newTrace("database_$operation")
        trace.start()
        databaseTraces[traceId] = trace
        return traceId
    }
    
    fun stopDatabaseTrace(traceId: String, queryTime: Long, resultCount: Int) {
        val trace = databaseTraces[traceId] ?: return
        
        trace.putMetric("query_time_ms", queryTime)
        trace.putMetric("result_count", resultCount.toLong())
        trace.stop()
        databaseTraces.remove(traceId)
        
        trackEvent("database_query", mapOf(
            "operation" to "query",
            "query_time" to queryTime,
            "result_count" to resultCount
        ))
    }
    
    // MARK: - Screen Tracking
    
    fun trackScreenView(screenName: String) {
        firebaseAnalytics.logEvent(FirebaseAnalytics.Event.SCREEN_VIEW) {
            param(FirebaseAnalytics.Param.SCREEN_NAME, screenName)
            param(FirebaseAnalytics.Param.SCREEN_CLASS, screenName)
        }
        trackEvent("screen_view", mapOf("screen_name" to screenName))
    }
    
    // MARK: - Error Tracking
    
    fun trackError(error: Throwable, context: String? = null) {
        val params = mutableMapOf<String, Any>("error_message" to (error.message ?: "Unknown error"))
        context?.let { ctx -> params["context"] = ctx }
        trackEvent("error_occurred", params)
        crashlytics.recordException(error)
    }
    
    // MARK: - Business Events
    
    fun trackSearch(query: String, resultCount: Int) {
        trackEvent("search_performed", mapOf(
            "search_query" to query,
            "result_count" to resultCount
        ))
    }
    
    fun trackCountryView(countryCode: String, countryName: String) {
        trackEvent("country_details_viewed", mapOf(
            "country_code" to countryCode,
            "country_name" to countryName
        ))
    }
    
    fun trackPushPermissionRequested() {
        trackEvent("push_permission_requested")
    }
    
    fun trackPushPermissionResult(granted: Boolean) {
        val eventName = if (granted) "push_permission_granted" else "push_permission_denied"
        trackEvent(eventName)
    }
}
