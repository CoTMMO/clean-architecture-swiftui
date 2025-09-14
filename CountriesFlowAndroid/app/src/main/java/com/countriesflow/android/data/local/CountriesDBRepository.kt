package com.countriesflow.android.data.local

import com.countriesflow.android.data.local.dao.CountryDao
import com.countriesflow.android.data.local.entity.*
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetails
import com.countriesflow.android.data.model.CountryDetailsIntermediate
import com.countriesflow.android.data.model.Currency
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map
import javax.inject.Inject
import javax.inject.Singleton

interface CountriesDBRepository {
    fun hasLoadedCountries(): Flow<Boolean>
    fun storeCountries(countries: List<Country>): Flow<Unit>
    fun getCountries(search: String, locale: String): Flow<List<Country>>
    fun storeCountryDetails(details: CountryDetailsIntermediate, country: Country): Flow<CountryDetails?>
    fun getCountryDetails(country: Country): Flow<CountryDetails?>
}

@Singleton
class RealCountriesDBRepository @Inject constructor(
    private val dao: CountryDao
) : CountriesDBRepository {
    
    override fun hasLoadedCountries(): Flow<Boolean> = flow {
        val count = dao.hasLoadedCountries()
        emit(count > 0)
    }
    
    override fun storeCountries(countries: List<Country>): Flow<Unit> = flow {
        val countryEntities = countries.map { country ->
            CountryEntity(
                alpha3Code = country.alpha3Code,
                name = country.name,
                population = country.population,
                flagUrl = country.flag
            )
        }
        
        val translationEntities = countries.flatMap { country ->
            country.translations.mapNotNull { (locale, name) ->
                name?.let {
                    NameTranslationEntity(
                        countryCode = country.alpha3Code,
                        locale = locale,
                        name = it
                    )
                }
            }
        }
        
        dao.insertCountries(countryEntities)
        dao.insertNameTranslations(translationEntities)
        emit(Unit)
    }
    
    override fun getCountries(search: String, locale: String): Flow<List<Country>> {
        return dao.getCountries(search, locale, 50, 0).map { countryWithTranslations ->
            countryWithTranslations.map { it.toCountry() }
        }
    }
    
    override fun storeCountryDetails(
        details: CountryDetailsIntermediate, 
        country: Country
    ): Flow<CountryDetails?> = flow {
        // Store country details
        val detailsEntity = CountryDetailsEntity(
            countryCode = country.alpha3Code,
            capital = details.capital
        )
        dao.insertCountryDetails(detailsEntity)
        
        // Store currencies
        val currencyEntities = details.currencies.map { currency ->
            CurrencyEntity(
                code = currency.code,
                name = currency.name,
                symbol = currency.symbol
            )
        }
        dao.insertCurrencies(currencyEntities)
        
        // Store country-currency relationships
        val countryCurrencyEntities = details.currencies.map { currency ->
            CountryCurrencyEntity(
                countryCode = country.alpha3Code,
                currencyCode = currency.code
            )
        }
        dao.insertCountryCurrencies(countryCurrencyEntities)
        
        // Store borders
        val borderEntities = details.borders.map { borderCode ->
            CountryBorderEntity(
                countryCode = country.alpha3Code,
                borderCountryCode = borderCode
            )
        }
        dao.insertCountryBorders(borderEntities)
        
        // Get the stored details
        val storedDetails = dao.getCountryDetails(country.alpha3Code)
        emit(storedDetails?.toCountryDetails())
    }
    
    override fun getCountryDetails(country: Country): Flow<CountryDetails?> = flow {
        val details = dao.getCountryDetails(country.alpha3Code)
        emit(details?.toCountryDetails())
    }
}

private fun CountryWithTranslations.toCountry(): Country {
    val translations = translations.associate { it.locale to it.name }
    return Country(
        name = country.name,
        translations = translations,
        population = country.population,
        flag = country.flagUrl,
        alpha3Code = country.alpha3Code
    )
}

private fun CountryDetailsWithRelations.toCountryDetails(): CountryDetails {
    val currencies = currencies.map { it.currency.toCurrency() }
    val neighbors = borders.map { border ->
        // In a real app, you'd fetch the neighbor country details
        // For now, we'll create a minimal country object
        Country(
            name = border.borderCountryCode,
            translations = emptyMap(),
            population = 0,
            flag = null,
            alpha3Code = border.borderCountryCode
        )
    }
    
    return CountryDetails(
        capital = details.capital,
        currencies = currencies,
        neighbors = neighbors
    )
}

private fun CurrencyEntity.toCurrency(): Currency {
    return Currency(
        code = code,
        name = name,
        symbol = symbol
    )
}
