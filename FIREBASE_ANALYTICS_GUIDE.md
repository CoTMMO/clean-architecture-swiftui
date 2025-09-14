# Firebase Analytics Integration Guide

## Tổng quan

Firebase Analytics đã được tích hợp vào cả hai nền tảng (iOS và Android) với các tính năng:

- **Event Tracking**: Theo dõi các sự kiện người dùng
- **Performance Monitoring**: Giám sát hiệu suất API và database
- **Error Tracking**: Theo dõi lỗi và crash
- **Screen Tracking**: Theo dõi navigation và screen views
- **Custom Events**: Sự kiện tùy chỉnh cho business logic

## Cấu hình Firebase

### 1. iOS Configuration

#### Dependencies (Podfile)
```ruby
pod 'Firebase/Analytics'
pod 'Firebase/Performance'
pod 'Firebase/Crashlytics'
```

#### GoogleService-Info.plist
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>API_KEY</key>
    <string>YOUR_IOS_API_KEY</string>
    <key>PROJECT_ID</key>
    <string>countries-flow-app</string>
    <!-- ... other keys ... -->
</dict>
</plist>
```

### 2. Android Configuration

#### Dependencies (build.gradle.kts)
```kotlin
// Firebase BOM
implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
implementation("com.google.firebase:firebase-analytics-ktx")
implementation("com.google.firebase:firebase-perf-ktx")
implementation("com.google.firebase:firebase-crashlytics-ktx")

// Plugins
id("com.google.gms.google-services")
id("com.google.firebase.crashlytics")
```

#### google-services.json
```json
{
  "project_info": {
    "project_id": "countries-flow-app",
    "project_number": "123456789012"
  },
  "client": [
    {
      "client_info": {
        "package_name": "com.countriesflow.android"
      }
    }
  ]
}
```

## Analytics Events

### 1. Standard Events

| Event | iOS | Android | Mô tả |
|-------|-----|---------|-------|
| App Launch | `app_launched` | `app_launched` | App được khởi động |
| Screen View | `countries_list_viewed` | `countries_list_viewed` | Xem màn hình |
| Search | `search_performed` | `search_performed` | Thực hiện tìm kiếm |
| Country View | `country_details_viewed` | `country_details_viewed` | Xem chi tiết quốc gia |
| Push Permission | `push_permission_requested` | `push_permission_requested` | Yêu cầu quyền push |

### 2. Performance Events

| Event | iOS | Android | Mô tả |
|-------|-----|---------|-------|
| API Call | `api_call_started` | `api_call_started` | Bắt đầu API call |
| API Success | `api_call_completed` | `api_call_completed` | API call thành công |
| API Error | `api_call_failed` | `api_call_failed` | API call thất bại |
| Database Query | `database_query` | `database_query` | Thực hiện database query |

### 3. Error Events

| Event | iOS | Android | Mô tả |
|-------|-----|---------|-------|
| Error | `error_occurred` | `error_occurred` | Xảy ra lỗi |
| Crash | Crashlytics | Crashlytics | App crash |

## Performance Monitoring

### 1. API Response Time Tracking

#### iOS
```swift
// Tự động tracking với AnalyticsManager
let traceId = analytics.startAPITrace(endpoint: "countries")
// ... API call ...
analytics.stopAPITrace(traceId: traceId, success: true, responseTime: 1.5)
```

#### Android
```kotlin
// Tự động tracking với AnalyticsManager
val traceId = analytics.startAPITrace("countries")
// ... API call ...
analytics.stopAPITrace(traceId, success = true, responseTime = 1500L)
```

### 2. Database Performance

#### iOS
```swift
// Tự động tracking database operations
let traceId = analytics.startDatabaseTrace(operation: "search_countries")
// ... Database query ...
analytics.stopDatabaseTrace(traceId: traceId, queryTime: 0.1, resultCount: 50)
```

#### Android
```kotlin
// Tự động tracking database operations
val traceId = analytics.startDatabaseTrace("search_countries")
// ... Database query ...
analytics.stopDatabaseTrace(traceId, queryTime = 100L, resultCount = 50)
```

## Custom Events

### 1. Business Events

#### iOS
```swift
// Track search với parameters
analytics.trackSearch(query: "Vietnam", resultCount: 1)

// Track country view
analytics.trackCountryView(country: country)

// Track push permission
analytics.trackPushPermissionRequested()
analytics.trackPushPermissionResult(granted: true)
```

#### Android
```kotlin
// Track search với parameters
analytics.trackSearch("Vietnam", 1)

// Track country view
analytics.trackCountryView("VNM", "Vietnam")

// Track push permission
analytics.trackPushPermissionRequested()
analytics.trackPushPermissionResult(true)
```

### 2. Error Tracking

#### iOS
```swift
// Track error với context
analytics.trackError(error, context: "api_call_countries")
```

#### Android
```kotlin
// Track error với context
analytics.trackError(error, "api_call_countries")
```

## Screen Tracking

### 1. iOS (SwiftUI)
```swift
// Tự động tracking với ViewModifier
CountriesList()
    .trackScreen("countries_list")

CountryDetails()
    .trackScreen("country_details")
```

### 2. Android (Compose)
```kotlin
// Tự động tracking với Composable
@Composable
fun CountriesListScreen() {
    val analytics = remember { AnalyticsManager(LocalContext.current) }
    LaunchedEffect(Unit) {
        analytics.trackScreenView("countries_list")
    }
    // ... UI content ...
}
```

## Firebase Console

### 1. Events Dashboard
- **Real-time**: Xem events real-time
- **Audience**: Phân tích người dùng
- **Conversions**: Theo dõi conversion funnel

### 2. Performance Dashboard
- **API Performance**: Response time, success rate
- **Database Performance**: Query time, result count
- **App Performance**: Startup time, memory usage

### 3. Crashlytics Dashboard
- **Crashes**: Crash reports và stack traces
- **Non-fatal**: Non-fatal errors
- **Breadcrumbs**: User actions trước khi crash

## Best Practices

### 1. Event Naming
- Sử dụng snake_case: `country_details_viewed`
- Tên mô tả rõ ràng: `search_performed` thay vì `search`
- Consistent naming giữa iOS và Android

### 2. Parameters
- Sử dụng standard parameters: `country_code`, `search_query`
- Limit parameters: Tối đa 25 parameters per event
- Data types: String, Number, Boolean

### 3. Performance
- Batch events: Không gửi quá nhiều events cùng lúc
- Background processing: Analytics chạy background
- Network optimization: Firebase tự động optimize

### 4. Privacy
- User consent: Tuân thủ GDPR, CCPA
- Data retention: Cấu hình data retention policy
- Anonymization: Không gửi PII data

## Debugging

### 1. iOS Debug
```swift
// Enable debug logging
Analytics.setAnalyticsCollectionEnabled(true)

// Debug events
#if DEBUG
print("📊 Analytics Event: \(event.rawValue)")
print("📊 Parameters: \(eventParameters)")
#endif
```

### 2. Android Debug
```kotlin
// Enable debug logging
FirebaseAnalytics.getInstance(this).setAnalyticsCollectionEnabled(true)

// Debug events
Log.d("Analytics", "Event: ${event.eventName}")
Log.d("Analytics", "Parameters: $eventParameters")
```

### 3. Firebase Console Debug
- **DebugView**: Xem events real-time
- **StreamView**: Live event stream
- **Validation**: Validate event parameters

## Monitoring & Alerts

### 1. Performance Alerts
- API response time > 5s
- Database query time > 1s
- Error rate > 5%

### 2. Business Alerts
- Search success rate < 80%
- Country details load failure > 10%
- Push permission denial > 50%

### 3. Custom Dashboards
- Create custom dashboards trong Firebase Console
- Set up automated reports
- Configure email alerts

## Troubleshooting

### 1. Common Issues
- **Events not showing**: Check network connection, Firebase configuration
- **Performance data missing**: Verify Performance SDK integration
- **Crashlytics not working**: Check Crashlytics configuration

### 2. Debug Steps
1. Verify Firebase configuration files
2. Check network connectivity
3. Enable debug logging
4. Test with Firebase Console DebugView
5. Check Firebase Console for data

### 3. Support
- Firebase Documentation: https://firebase.google.com/docs
- Firebase Support: https://firebase.google.com/support
- Community Forums: https://firebase.google.com/community
