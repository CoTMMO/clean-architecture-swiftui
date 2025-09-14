# Build Configurations for Multi-Environment Support

## Overview
This document outlines the build configurations needed to support DEV, SANDBOX, and PROD environments.

## Xcode Project Configuration

### 1. Build Configurations
Create three build configurations in Xcode:

1. **Debug-Dev**
   - Based on: Debug
   - Identifier: com.example.CountriesSwiftUI.dev
   - Preprocessor Macros: `DEV=1`, `DEBUG=1`

2. **Release-Sandbox**
   - Based on: Release
   - Identifier: com.example.CountriesSwiftUI.sandbox
   - Preprocessor Macros: `SANDBOX=1`

3. **Release-Production**
   - Based on: Release
   - Identifier: com.example.CountriesSwiftUI
   - Preprocessor Macros: `PROD=1`

### 2. Scheme Configuration

#### Dev Scheme
- Build Configuration: Debug-Dev
- Environment Variables:
  - `ENVIRONMENT=development`
  - `API_BASE_URL=https://dev-api.countries.com/v2`
  - `FIREBASE_CONFIG=GoogleService-Info-Dev.plist`

#### Sandbox Scheme
- Build Configuration: Release-Sandbox
- Environment Variables:
  - `ENVIRONMENT=sandbox`
  - `API_BASE_URL=https://sandbox-api.countries.com/v2`
  - `FIREBASE_CONFIG=GoogleService-Info-Sandbox.plist`

#### Production Scheme
- Build Configuration: Release-Production
- Environment Variables:
  - `ENVIRONMENT=production`
  - `API_BASE_URL=https://restcountries.com/v2`
  - `FIREBASE_CONFIG=GoogleService-Info.plist`

## Firebase Configuration Files

### Required Files
1. `GoogleService-Info-Dev.plist` - Development environment
2. `GoogleService-Info-Sandbox.plist` - Sandbox environment
3. `GoogleService-Info.plist` - Production environment

### File Management
- Each environment should have its own Firebase project
- Config files should be added to the appropriate build target
- Never commit production config files to version control

## Bundle Identifier Strategy

### Development
- Base: `com.example.CountriesSwiftUI`
- Suffix: `.dev`
- Final: `com.example.CountriesSwiftUI.dev`

### Sandbox
- Base: `com.example.CountriesSwiftUI`
- Suffix: `.sandbox`
- Final: `com.example.CountriesSwiftUI.sandbox`

### Production
- Base: `com.example.CountriesSwiftUI`
- Suffix: None
- Final: `com.example.CountriesSwiftUI`

## Environment Detection

The app uses preprocessor macros to detect the environment:

```swift
#if DEV
    return .development
#elseif SANDBOX
    return .sandbox
#elseif PROD
    return .production
#else
    return detectFromBundleIdentifier()
#endif
```

## Testing Strategy

### Unit Tests
- Use `Debug-Dev` configuration
- Mock external dependencies
- Test environment switching logic

### Integration Tests
- Use `Release-Sandbox` configuration
- Test against sandbox APIs
- Validate environment-specific behavior

### UI Tests
- Use `Release-Sandbox` configuration
- Test debug overlay functionality
- Validate environment switching UI

## Deployment Strategy

### Development
- Deploy to TestFlight internal testing
- Use development Firebase project
- Enable debug features

### Sandbox
- Deploy to TestFlight external testing
- Use sandbox Firebase project
- Enable debug features for testing

### Production
- Deploy to App Store
- Use production Firebase project
- Disable debug features

## Security Considerations

1. **API Keys**: Store in environment-specific config files
2. **Secrets**: Use Keychain for sensitive data
3. **Firebase**: Separate projects for each environment
4. **Analytics**: Separate tracking for each environment

## Monitoring

### Development
- Debug logging enabled
- Crashlytics disabled
- Analytics for debugging only

### Sandbox
- Info logging enabled
- Crashlytics enabled
- Analytics for testing

### Production
- Error logging only
- Crashlytics enabled
- Full analytics tracking

## CI/CD Pipeline

### Build Steps
1. Detect environment from branch/PR
2. Set appropriate build configuration
3. Configure Firebase project
4. Run tests
5. Deploy to appropriate destination

### Branch Strategy
- `develop` → Development environment
- `staging` → Sandbox environment
- `main` → Production environment
