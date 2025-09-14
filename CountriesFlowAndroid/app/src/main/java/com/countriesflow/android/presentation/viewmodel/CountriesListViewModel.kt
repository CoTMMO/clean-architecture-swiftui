package com.countriesflow.android.presentation.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.countriesflow.android.analytics.FirebaseTracker
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.Loadable
import com.countriesflow.android.data.model.Permission
import com.countriesflow.android.domain.service.CountriesService
import com.countriesflow.android.domain.service.UserPermissionsService
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class CountriesListViewModel @Inject constructor(
    private val countriesService: CountriesService,
    private val userPermissionsService: UserPermissionsService,
    private val firebaseTracker: FirebaseTracker
) : ViewModel() {
    
    private val _countries = MutableStateFlow<Loadable<List<Country>>>(Loadable.NotRequested)
    val countries: StateFlow<Loadable<List<Country>>> = _countries.asStateFlow()
    
    private val _searchText = MutableStateFlow("")
    val searchText: StateFlow<String> = _searchText.asStateFlow()
    
    private val _canRequestPushPermission = MutableStateFlow(false)
    val canRequestPushPermission: StateFlow<Boolean> = _canRequestPushPermission.asStateFlow()
    
    private val _selectedCountry = MutableStateFlow<String?>(null)
    val selectedCountry: StateFlow<String?> = _selectedCountry.asStateFlow()
    
    init {
        loadCountries()
        checkPushPermissionStatus()
    }
    
    fun updateSearchText(text: String) {
        _searchText.value = text
        loadCountries()
    }
    
    fun selectCountry(countryCode: String) {
        _selectedCountry.value = countryCode
    }
    
    fun requestPushPermission() {
        firebaseTracker.trackPushPermissionRequested()
        viewModelScope.launch {
            userPermissionsService.requestPermission(Permission.PUSH_NOTIFICATIONS)
                .onEach { status ->
                    _canRequestPushPermission.value = status == com.countriesflow.android.data.model.PermissionStatus.NOT_REQUESTED || 
                                                     status == com.countriesflow.android.data.model.PermissionStatus.DENIED
                    firebaseTracker.trackPushPermissionResult(status == com.countriesflow.android.data.model.PermissionStatus.GRANTED)
                }
                .launchIn(this)
        }
    }
    
    private fun loadCountries() {
        viewModelScope.launch {
            countriesService.loadCountries(_searchText.value, "en")
                .onEach { loadable ->
                    _countries.value = loadable
                    
                    // Track search analytics
                    if (_searchText.value.isNotEmpty()) {
                        val resultCount = when (loadable) {
                            is Loadable.Loaded -> loadable.value.size
                            is Loadable.Loading -> loadable.last?.size ?: 0
                            else -> 0
                        }
                        firebaseTracker.trackSearch(_searchText.value, resultCount)
                    }
                }
                .launchIn(this)
        }
    }
    
    private fun checkPushPermissionStatus() {
        val status = userPermissionsService.getPermissionStatus(Permission.PUSH_NOTIFICATIONS)
        _canRequestPushPermission.value = status == com.countriesflow.android.data.model.PermissionStatus.NOT_REQUESTED || 
                                         status == com.countriesflow.android.data.model.PermissionStatus.DENIED
    }
}
