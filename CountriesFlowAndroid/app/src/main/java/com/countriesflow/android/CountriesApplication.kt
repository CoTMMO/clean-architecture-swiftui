package com.countriesflow.android

import android.app.Application
import com.google.firebase.FirebaseApp
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.google.firebase.perf.FirebasePerformance
import dagger.hilt.android.HiltAndroidApp
import javax.inject.Inject

@HiltAndroidApp
class CountriesApplication : Application() {
    
    @Inject
    lateinit var firebaseTracker: com.countriesflow.android.analytics.FirebaseTracker
    
    override fun onCreate() {
        super.onCreate()
        
        // Initialize Firebase
        FirebaseApp.initializeApp(this)
        
        // Initialize Firebase Performance
        FirebasePerformance.getInstance().isPerformanceCollectionEnabled = true
        
        // Initialize Firebase Crashlytics
        FirebaseCrashlytics.getInstance().setCrashlyticsCollectionEnabled(true)
        
        // Track app launch
        firebaseTracker.trackEvent("app_launched")
    }
}
