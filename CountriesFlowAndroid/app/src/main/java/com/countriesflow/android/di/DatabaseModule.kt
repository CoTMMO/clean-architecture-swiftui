package com.countriesflow.android.di

import android.content.Context
import androidx.room.Room
import com.countriesflow.android.data.local.CountriesDatabase
import com.countriesflow.android.data.local.dao.CountryDao
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {
    
    @Provides
    @Singleton
    fun provideCountriesDatabase(@ApplicationContext context: Context): CountriesDatabase {
        return Room.databaseBuilder(
            context.applicationContext,
            CountriesDatabase::class.java,
            "countries_database"
        ).build()
    }
    
    @Provides
    fun provideCountryDao(database: CountriesDatabase): CountryDao {
        return database.countryDao()
    }
}
