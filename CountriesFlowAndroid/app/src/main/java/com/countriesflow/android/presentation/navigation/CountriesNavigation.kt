package com.countriesflow.android.presentation.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.presentation.ui.screens.CountriesListScreen
import com.countriesflow.android.presentation.ui.screens.CountryDetailsScreen

@Composable
fun CountriesNavigation(
    navController: NavHostController = rememberNavController()
) {
    NavHost(
        navController = navController,
        startDestination = "countries_list"
    ) {
        composable("countries_list") {
            CountriesListScreen(
                onCountryClick = { country ->
                    navController.navigate("country_details/${country.alpha3Code}")
                }
            )
        }
        
        composable("country_details/{countryCode}") { backStackEntry ->
            val countryCode = backStackEntry.arguments?.getString("countryCode") ?: ""
            // In a real app, you'd get the country from a repository or pass it as argument
            // For now, we'll create a minimal country object
            val country = Country(
                name = countryCode,
                translations = emptyMap(),
                population = 0,
                flag = null,
                alpha3Code = countryCode
            )
            
            CountryDetailsScreen(
                country = country,
                onBackClick = { navController.popBackStack() },
                onNeighborClick = { neighbor ->
                    navController.navigate("country_details/${neighbor.alpha3Code}")
                }
            )
        }
    }
}
