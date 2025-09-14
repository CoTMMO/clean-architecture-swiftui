# Kiến trúc Countries Flow Android

## Tổng quan

Dự án Countries Flow Android được phát triển dựa trên Clean Architecture với các công nghệ hiện đại của Android. Đây là phiên bản Android tương ứng với dự án iOS gốc, sử dụng Kotlin Flow thay cho Combine và Jetpack Compose thay cho SwiftUI.

## So sánh công nghệ

| iOS               | Android tương ứng               | Mô tả |
| ----------------- | ------------------------------- | ----- |
| **Combine**       | **Kotlin Flow** ✅              | Reactive programming framework |
| @Published        | `MutableStateFlow` / `LiveData` | State management |
| SwiftUI + Combine | Jetpack Compose + Flow          | UI framework |
| Core Data         | Room Database                   | Local data persistence |
| URLSession        | Retrofit                        | Network layer |
| Custom DI         | Hilt (Dagger)                   | Dependency injection |

## Kiến trúc Clean Architecture

### 1. Presentation Layer
- **Jetpack Compose**: Declarative UI framework
- **ViewModel**: Quản lý UI state và business logic
- **Navigation**: Compose Navigation cho navigation
- **StateFlow**: Reactive state management

### 2. Domain Layer
- **Services**: Business logic và use cases
- **Models**: Domain entities
- **Interfaces**: Repository contracts

### 3. Data Layer
- **Repositories**: Implement data access
- **Local**: Room Database cho offline storage
- **Remote**: Retrofit cho API calls
- **Models**: Data transfer objects

### 4. Infrastructure
- **Hilt**: Dependency injection
- **Room**: Local database
- **Retrofit**: Network client
- **Coil**: Image loading

## Cấu trúc thư mục

```
app/src/main/java/com/countriesflow/android/
├── data/
│   ├── local/                    # Room Database
│   │   ├── entity/              # Database entities
│   │   │   └── CountryEntity.kt
│   │   ├── dao/                 # Data Access Objects
│   │   │   └── CountryDao.kt
│   │   ├── CountriesDatabase.kt # Database configuration
│   │   └── CountriesDBRepository.kt # Local data source
│   ├── remote/                   # Network layer
│   │   ├── CountriesApi.kt      # Retrofit API interface
│   │   └── CountriesWebRepository.kt # Remote data source
│   └── model/                    # Data models
│       ├── Country.kt           # Main data models
│       ├── Loadable.kt          # Loading state wrapper
│       └── AppState.kt          # Application state
├── domain/
│   └── service/                  # Business logic
│       ├── CountriesService.kt  # Main business logic
│       └── UserPermissionsService.kt # Permission handling
├── presentation/
│   ├── ui/
│   │   ├── components/          # Reusable UI components
│   │   │   ├── CountryCard.kt
│   │   │   ├── SearchBar.kt
│   │   │   ├── LoadingIndicator.kt
│   │   │   ├── ErrorView.kt
│   │   │   └── DetailRow.kt
│   │   └── screens/             # Screen composables
│   │       ├── CountriesListScreen.kt
│   │       └── CountryDetailsScreen.kt
│   ├── viewmodel/               # ViewModels
│   │   ├── CountriesListViewModel.kt
│   │   └── CountryDetailsViewModel.kt
│   └── navigation/              # Navigation
│       └── CountriesNavigation.kt
├── di/                          # Dependency Injection
│   ├── NetworkModule.kt         # Network dependencies
│   ├── DatabaseModule.kt        # Database dependencies
│   └── AppModule.kt             # Application dependencies
└── ui/theme/                    # Material Design theme
    ├── Theme.kt
    ├── Color.kt
    └── Type.kt
```

## Data Flow

### 1. Countries List Flow
```
UI (Compose) → ViewModel → Service → Repository → API/Database → Flow → UI
```

### 2. State Management
- **Loadable<T>**: Wrapper cho loading states (NotRequested, Loading, Loaded, Failed)
- **StateFlow**: Reactive state management
- **ViewModel**: Quản lý UI state và business logic

### 3. Dependency Injection
- **Hilt**: Automatic dependency injection
- **Modules**: Tách biệt dependencies theo chức năng
- **Scopes**: Singleton cho repositories, ViewModel cho UI

## Tính năng chính

### 1. Countries List
- Hiển thị danh sách các quốc gia
- Tìm kiếm theo tên quốc gia
- Lazy loading với pagination
- Offline support với Room

### 2. Country Details
- Chi tiết quốc gia (thủ đô, dân số, mã quốc gia)
- Danh sách tiền tệ
- Nước láng giềng
- Hiển thị cờ quốc gia

### 3. Offline Support
- Cache dữ liệu trong Room Database
- Sync với API khi có kết nối
- Hiển thị dữ liệu cached khi offline

## Testing Strategy

### 1. Unit Tests
- ViewModel tests với MockK
- Repository tests với in-memory database
- Service tests với mock repositories

### 2. Integration Tests
- Database tests với Room
- API tests với MockWebServer
- End-to-end tests với Compose Testing

### 3. UI Tests
- Compose UI tests
- Navigation tests
- State management tests

## Performance Optimizations

### 1. Database
- Lazy loading với pagination
- Efficient queries với indexes
- Background threading

### 2. Network
- Request caching
- Error handling và retry logic
- Background sync

### 3. UI
- LazyColumn cho large lists
- Image caching với Coil
- State hoisting cho performance

## Security

### 1. Network
- HTTPS only
- Certificate pinning (có thể thêm)
- Request/Response validation

### 2. Data
- Room database encryption
- Secure storage cho sensitive data
- Input validation

## Monitoring & Analytics

### 1. Crash Reporting
- Firebase Crashlytics
- Custom error handling

### 2. Performance
- Firebase Performance
- Custom metrics

### 3. Analytics
- Firebase Analytics
- Custom events tracking

## Deployment

### 1. Build Variants
- Debug: Development với logging
- Release: Production với optimizations

### 2. CI/CD
- GitHub Actions
- Automated testing
- Code quality checks

### 3. Distribution
- Google Play Store
- Internal testing
- Beta releases
