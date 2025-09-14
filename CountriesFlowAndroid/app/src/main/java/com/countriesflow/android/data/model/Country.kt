package com.countriesflow.android.data.model

import android.os.Parcelable
import kotlinx.parcelize.Parcelize
import kotlinx.serialization.Serializable

@Serializable
@Parcelize
data class Country(
    val name: String,
    val translations: Map<String, String?>,
    val population: Int,
    val flag: String?,
    val alpha3Code: String
) : Parcelable {
    
    fun getLocalizedName(locale: String): String {
        return translations[locale] ?: name
    }
    
    fun getFlagUrl(): String? {
        return flag?.let { flagValue ->
            if (flagValue.length == 2) {
                "https://flagcdn.com/w640/${flagValue.lowercase()}.jpg"
            } else {
                flagValue
            }
        }
    }
}

@Serializable
@Parcelize
data class CountryDetails(
    val capital: String,
    val currencies: List<Currency>,
    val neighbors: List<Country>
) : Parcelable

@Serializable
@Parcelize
data class Currency(
    val code: String,
    val symbol: String?,
    val name: String
) : Parcelable {
    val title: String
        get() = name + (symbol?.let { " $it" } ?: "")
}

@Serializable
data class CountryDetailsIntermediate(
    val capital: String,
    val currencies: List<Currency>,
    val borders: List<String>
)
