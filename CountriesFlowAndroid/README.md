# Countries Flow Android

Đây là phiên bản Android của ứng dụng Countries, được phát triển với Clean Architecture và sử dụng các công nghệ hiện đại của Android.

## Công nghệ sử dụng

| iOS               | Android tương ứng               |
| ----------------- | ------------------------------- |
| **Combine**       | **Kotlin Flow** ✅ (chuẩn)       |
| @Published        | `MutableStateFlow` / `LiveData` |
| SwiftUI + Combine | Jetpack Compose + Flow          |

## Kiến trúc

Dự án sử dụng Clean Architecture với các layer:

- **Presentation Layer**: Jetpack Compose UI + ViewModel
- **Domain Layer**: Services và business logic
- **Data Layer**: Repositories (Web + Local Database)
- **Infrastructure**: Room Database, Retrofit, Hilt DI

## Tính năng

- ✅ Danh sách các quốc gia với tìm kiếm
- ✅ Chi tiết quốc gia (thủ đô, tiền tệ, nước láng giềng)
- ✅ Lưu trữ offline với Room Database
- ✅ Reactive UI với Kotlin Flow
- ✅ Dependency Injection với Hilt
- ✅ Material Design 3

## Cấu trúc dự án

```
app/src/main/java/com/countriesflow/android/
├── data/
│   ├── local/           # Room Database
│   │   ├── entity/      # Database entities
│   │   ├── dao/         # Data Access Objects
│   │   └── CountriesDatabase.kt
│   ├── remote/          # Network layer
│   │   ├── CountriesApi.kt
│   │   └── CountriesWebRepository.kt
│   └── model/           # Data models
├── domain/
│   └── service/         # Business logic
├── presentation/
│   ├── ui/
│   │   ├── components/  # Reusable UI components
│   │   └── screens/     # Screen composables
│   ├── viewmodel/       # ViewModels
│   └── navigation/      # Navigation
├── di/                  # Dependency Injection modules
└── ui/theme/           # Material Design theme
```

## Cài đặt

1. Clone repository
2. Mở project trong Android Studio
3. Sync Gradle files
4. Chạy ứng dụng

## API

Ứng dụng sử dụng REST Countries API: https://restcountries.com/

## So sánh với iOS

### State Management
- **iOS**: `@Published` properties với Combine
- **Android**: `MutableStateFlow` với Kotlin Flow

### UI Framework
- **iOS**: SwiftUI với declarative syntax
- **Android**: Jetpack Compose với declarative syntax

### Data Persistence
- **iOS**: Core Data
- **Android**: Room Database

### Dependency Injection
- **iOS**: Custom DI container
- **Android**: Hilt (Dagger)

### Networking
- **iOS**: URLSession với Combine
- **Android**: Retrofit với Kotlin Flow

## Tương lai

- [ ] Unit tests
- [ ] UI tests
- [ ] Push notifications
- [ ] Dark theme
- [ ] Offline mode improvements
- [ ] Image caching
