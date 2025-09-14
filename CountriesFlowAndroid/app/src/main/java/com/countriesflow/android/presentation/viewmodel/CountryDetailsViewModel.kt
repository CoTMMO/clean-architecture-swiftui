package com.countriesflow.android.presentation.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.countriesflow.android.analytics.FirebaseTracker
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetails
import com.countriesflow.android.data.model.Loadable
import com.countriesflow.android.domain.service.CountriesService
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class CountryDetailsViewModel @Inject constructor(
    private val countriesService: CountriesService,
    private val firebaseTracker: FirebaseTracker
) : ViewModel() {
    
    private val _details = MutableStateFlow<Loadable<CountryDetails>>(Loadable.NotRequested)
    val details: StateFlow<Loadable<CountryDetails>> = _details.asStateFlow()
    
    private val _showDetailsSheet = MutableStateFlow(false)
    val showDetailsSheet: StateFlow<Boolean> = _showDetailsSheet.asStateFlow()
    
    fun loadCountryDetails(country: Country) {
        // Track country details view
        firebaseTracker.trackCountryView(country.alpha3Code, country.name)
        
        viewModelScope.launch {
            countriesService.loadCountryDetails(country)
                .onEach { loadable ->
                    _details.value = loadable
                }
                .launchIn(this)
        }
    }
    
    fun showCountryDetailsSheet() {
        _showDetailsSheet.value = true
    }
    
    fun hideCountryDetailsSheet() {
        _showDetailsSheet.value = false
    }
}
