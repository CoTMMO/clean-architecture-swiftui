package com.countriesflow.android.data.local

import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import android.content.Context
import com.countriesflow.android.data.local.dao.CountryDao
import com.countriesflow.android.data.local.entity.*

@Database(
    entities = [
        CountryEntity::class,
        NameTranslationEntity::class,
        CountryDetailsEntity::class,
        CurrencyEntity::class,
        CountryCurrencyEntity::class,
        CountryBorderEntity::class
    ],
    version = 1,
    exportSchema = false
)
abstract class CountriesDatabase : RoomDatabase() {
    
    abstract fun countryDao(): CountryDao
    
    companion object {
        @Volatile
        private var INSTANCE: CountriesDatabase? = null
        
        fun getDatabase(context: Context): CountriesDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    CountriesDatabase::class.java,
                    "countries_database"
                ).build()
                INSTANCE = instance
                instance
            }
        }
    }
}
