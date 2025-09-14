package com.countriesflow.android.data.model

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class AppState(
    val userData: UserData = UserData(),
    val routing: ViewRouting = ViewRouting(),
    val system: System = System(),
    val permissions: Permissions = Permissions()
)

data class UserData(
    // Similar to iOS, countries list is managed locally by CountriesList screen
    // for better performance with database search
)

data class ViewRouting(
    val countriesList: CountriesListRouting = CountriesListRouting(),
    val countryDetails: CountryDetailsRouting = CountryDetailsRouting()
)

data class CountriesListRouting(
    val selectedCountry: String? = null
)

data class CountryDetailsRouting(
    val showDetailsSheet: Boolean = false
)

data class System(
    val isActive: Boolean = false,
    val keyboardHeight: Int = 0
)

data class Permissions(
    val push: PermissionStatus = PermissionStatus.UNKNOWN
)

enum class PermissionStatus {
    UNKNOWN,
    NOT_REQUESTED,
    GRANTED,
    DENIED
}

enum class Permission {
    PUSH_NOTIFICATIONS
}

fun getPermissionKeyPath(permission: Permission): (AppState) -> PermissionStatus {
    return when (permission) {
        Permission.PUSH_NOTIFICATIONS -> { state -> state.permissions.push }
    }
}
