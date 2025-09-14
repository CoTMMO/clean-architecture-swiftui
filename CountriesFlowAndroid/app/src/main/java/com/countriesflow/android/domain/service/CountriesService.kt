package com.countriesflow.android.domain.service

import com.countriesflow.android.analytics.FirebaseTracker
import com.countriesflow.android.data.local.CountriesDBRepository
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetails
import com.countriesflow.android.data.model.Loadable
import com.countriesflow.android.data.remote.CountriesWebRepository
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOf
import javax.inject.Inject
import javax.inject.Singleton

interface CountriesService {
    fun refreshCountriesList(): Flow<Unit>
    fun loadCountries(search: String, locale: String): Flow<Loadable<List<Country>>>
    fun loadCountryDetails(country: Country): Flow<Loadable<CountryDetails>>
}

@Singleton
class RealCountriesService @Inject constructor(
    private val webRepository: CountriesWebRepository,
    private val dbRepository: CountriesDBRepository,
    private val firebaseTracker: FirebaseTracker
) : CountriesService {
    
    override fun refreshCountriesList(): Flow<Unit> = flow {
        val traceId = firebaseTracker.startAPITrace("refresh_countries")
        val startTime = System.currentTimeMillis()
        
        try {
            webRepository.loadCountries()
                .catch { throw it }
                .collect { countries ->
                    dbRepository.storeCountries(countries)
                        .catch { throw it }
                        .collect { }
                }
            
            val responseTime = System.currentTimeMillis() - startTime
            firebaseTracker.stopAPITrace(traceId, success = true, responseTime = responseTime)
        } catch (e: Exception) {
            val responseTime = System.currentTimeMillis() - startTime
            firebaseTracker.stopAPITrace(traceId, success = false, responseTime = responseTime)
            firebaseTracker.trackError(e, "refresh_countries")
            throw e
        }
    }
    
    override fun loadCountries(search: String, locale: String): Flow<Loadable<List<Country>>> = flow {
        emit(Loadable.Loading())
        
        try {
            // Check if we have data in database
            dbRepository.hasLoadedCountries()
                .catch { throw it }
                .collect { hasData ->
                    if (!hasData) {
                        // Load from web and store
                        refreshCountriesList()
                            .catch { throw it }
                            .collect { }
                    }
                    
                    // Load from database
                    dbRepository.getCountries(search, locale)
                        .catch { throw it }
                        .collect { countries ->
                            emit(Loadable.Loaded(countries))
                        }
                }
        } catch (e: Exception) {
            emit(Loadable.Failed(e))
        }
    }
    
    override fun loadCountryDetails(country: Country): Flow<Loadable<CountryDetails>> = flow {
        emit(Loadable.Loading())
        
        // Track country view
        firebaseTracker.trackCountryView(country.alpha3Code, country.name)
        
        try {
            // Try to get from database first
            dbRepository.getCountryDetails(country)
                .catch { throw it }
                .collect { details ->
                    if (details != null) {
                        emit(Loadable.Loaded(details))
                    } else {
                        // Load from web and store
                        val traceId = firebaseTracker.startAPITrace("country_details")
                        val startTime = System.currentTimeMillis()
                        
                        try {
                            webRepository.loadCountryDetails(country)
                                .catch { throw it }
                                .collect { intermediateDetails ->
                                    dbRepository.storeCountryDetails(intermediateDetails, country)
                                        .catch { throw it }
                                        .collect { storedDetails ->
                                            if (storedDetails != null) {
                                                emit(Loadable.Loaded(storedDetails))
                                            } else {
                                                emit(Loadable.Failed(Exception("Failed to store country details")))
                                            }
                                        }
                                }
                            
                            val responseTime = System.currentTimeMillis() - startTime
                            firebaseTracker.stopAPITrace(traceId, success = true, responseTime = responseTime)
                        } catch (e: Exception) {
                            val responseTime = System.currentTimeMillis() - startTime
                            firebaseTracker.stopAPITrace(traceId, success = false, responseTime = responseTime)
                            firebaseTracker.trackError(e, "country_details")
                            throw e
                        }
                    }
                }
        } catch (e: Exception) {
            emit(Loadable.Failed(e))
        }
    }
}
