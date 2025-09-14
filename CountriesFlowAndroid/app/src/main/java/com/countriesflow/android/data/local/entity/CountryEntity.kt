package com.countriesflow.android.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey
import androidx.room.Relation

@Entity(tableName = "countries")
data class CountryEntity(
    @PrimaryKey
    val alpha3Code: String,
    val name: String,
    val population: Int,
    val flagUrl: String?
)

@Entity(tableName = "name_translations")
data class NameTranslationEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,
    val countryCode: String,
    val locale: String,
    val name: String
)

@Entity(tableName = "country_details")
data class CountryDetailsEntity(
    @PrimaryKey
    val countryCode: String,
    val capital: String
)

@Entity(tableName = "currencies")
data class CurrencyEntity(
    @PrimaryKey
    val code: String,
    val name: String,
    val symbol: String?
)

@Entity(tableName = "country_currencies")
data class CountryCurrencyEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,
    val countryCode: String,
    val currencyCode: String
)

@Entity(tableName = "country_borders")
data class CountryBorderEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,
    val countryCode: String,
    val borderCountryCode: String
)
