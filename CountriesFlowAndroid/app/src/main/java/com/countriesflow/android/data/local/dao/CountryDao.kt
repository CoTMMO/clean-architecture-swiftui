package com.countriesflow.android.data.local.dao

import androidx.room.*
import com.countriesflow.android.data.local.entity.*
import kotlinx.coroutines.flow.Flow

@Dao
interface CountryDao {
    
    @Query("SELECT COUNT(*) FROM countries WHERE alpha3Code = 'USA' LIMIT 1")
    suspend fun hasLoadedCountries(): Int
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertCountries(countries: List<CountryEntity>)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertNameTranslations(translations: List<NameTranslationEntity>)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertCountryDetails(details: CountryDetailsEntity)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertCurrencies(currencies: List<CurrencyEntity>)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertCountryCurrencies(countryCurrencies: List<CountryCurrencyEntity>)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertCountryBorders(borders: List<CountryBorderEntity>)
    
    @Query("""
        SELECT * FROM countries 
        WHERE (:search = '' OR name LIKE '%' || :search || '%' OR 
               alpha3Code IN (
                   SELECT countryCode FROM name_translations 
                   WHERE locale = :locale AND name LIKE '%' || :search || '%'
               ))
        ORDER BY name ASC
        LIMIT :limit OFFSET :offset
    """)
    fun getCountries(search: String, locale: String, limit: Int, offset: Int): Flow<List<CountryWithTranslations>>
    
    @Query("""
        SELECT * FROM country_details 
        WHERE countryCode = :countryCode
        LIMIT 1
    """)
    suspend fun getCountryDetails(countryCode: String): CountryDetailsWithRelations?
    
    @Query("SELECT * FROM countries WHERE alpha3Code IN (:codes)")
    suspend fun getCountriesByCodes(codes: List<String>): List<CountryEntity>
}

data class CountryWithTranslations(
    @Embedded val country: CountryEntity,
    @Relation(
        parentColumn = "alpha3Code",
        entityColumn = "countryCode"
    )
    val translations: List<NameTranslationEntity>
)

data class CountryDetailsWithRelations(
    @Embedded val details: CountryDetailsEntity,
    @Relation(
        parentColumn = "countryCode",
        entityColumn = "countryCode"
    )
    val currencies: List<CountryCurrencyWithCurrency>,
    @Relation(
        parentColumn = "countryCode",
        entityColumn = "countryCode"
    )
    val borders: List<CountryBorderEntity>
)

data class CountryCurrencyWithCurrency(
    @Embedded val countryCurrency: CountryCurrencyEntity,
    @Relation(
        parentColumn = "currencyCode",
        entityColumn = "code"
    )
    val currency: CurrencyEntity
)
