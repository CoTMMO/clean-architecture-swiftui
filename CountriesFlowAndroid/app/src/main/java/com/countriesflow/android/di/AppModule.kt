package com.countriesflow.android.di

import android.content.Context
import com.countriesflow.android.data.local.CountriesDBRepository
import com.countriesflow.android.data.local.RealCountriesDBRepository
import com.countriesflow.android.data.local.dao.CountryDao
import com.countriesflow.android.data.remote.CountriesApi
import com.countriesflow.android.data.remote.CountriesWebRepository
import com.countriesflow.android.data.remote.RealCountriesWebRepository
import com.countriesflow.android.domain.service.CountriesService
import com.countriesflow.android.domain.service.RealCountriesService
import com.countriesflow.android.domain.service.RealUserPermissionsService
import com.countriesflow.android.domain.service.UserPermissionsService
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object AppModule {
    
    @Provides
    @Singleton
    fun provideCountriesWebRepository(api: CountriesApi): CountriesWebRepository {
        return RealCountriesWebRepository(api)
    }
    
    @Provides
    @Singleton
    fun provideCountriesDBRepository(dao: CountryDao): CountriesDBRepository {
        return RealCountriesDBRepository(dao)
    }
    
    @Provides
    @Singleton
    fun provideCountriesService(
        webRepository: CountriesWebRepository,
        dbRepository: CountriesDBRepository
    ): CountriesService {
        return RealCountriesService(webRepository, dbRepository)
    }
    
    @Provides
    @Singleton
    fun provideUserPermissionsService(@ApplicationContext context: Context): UserPermissionsService {
        return RealUserPermissionsService(context)
    }
}
