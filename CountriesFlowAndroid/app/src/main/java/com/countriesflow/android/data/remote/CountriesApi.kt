package com.countriesflow.android.data.remote

import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetailsIntermediate
import retrofit2.http.GET
import retrofit2.http.Path

interface CountriesApi {
    
    @GET("all")
    suspend fun getAllCountries(): List<Country>
    
    @GET("name/{name}")
    suspend fun getCountryDetails(@Path("name") name: String): List<CountryDetailsIntermediate>
}
