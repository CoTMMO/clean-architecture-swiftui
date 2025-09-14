package com.countriesflow.android.data.remote

import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetailsIntermediate
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import javax.inject.Inject
import javax.inject.Singleton

interface CountriesWebRepository {
    fun loadCountries(): Flow<List<Country>>
    fun loadCountryDetails(country: Country): Flow<CountryDetailsIntermediate>
}

@Singleton
class RealCountriesWebRepository @Inject constructor(
    private val api: CountriesApi
) : CountriesWebRepository {
    
    override fun loadCountries(): Flow<List<Country>> = flow {
        try {
            val countries = api.getAllCountries()
            emit(countries)
        } catch (e: Exception) {
            throw e
        }
    }
    
    override fun loadCountryDetails(country: Country): Flow<CountryDetailsIntermediate> = flow {
        try {
            val details = api.getCountryDetails(country.name)
            if (details.isEmpty()) {
                throw Exception("Country details not found")
            }
            emit(details.first())
        } catch (e: Exception) {
            throw e
        }
    }
}
