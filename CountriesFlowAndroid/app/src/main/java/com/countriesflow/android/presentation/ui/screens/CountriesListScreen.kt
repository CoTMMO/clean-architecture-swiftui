package com.countriesflow.android.presentation.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.countriesflow.android.R
import com.countriesflow.android.analytics.FirebaseTracker
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.Loadable
import com.countriesflow.android.presentation.ui.components.*
import com.countriesflow.android.presentation.viewmodel.CountriesListViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CountriesListScreen(
    onCountryClick: (Country) -> Unit,
    viewModel: CountriesListViewModel = hiltViewModel()
) {
    val countries by viewModel.countries.collectAsStateWithLifecycle()
    val searchText by viewModel.searchText.collectAsStateWithLifecycle()
    val canRequestPushPermission by viewModel.canRequestPushPermission.collectAsStateWithLifecycle()
    
    // Track screen view
    val firebaseTracker = remember { FirebaseTracker(LocalContext.current) }
    LaunchedEffect(Unit) {
        firebaseTracker.trackScreenView("countries_list")
    }
    
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.countries)) },
                actions = {
                    if (canRequestPushPermission) {
                        IconButton(onClick = { viewModel.requestPushPermission() }) {
                            Icon(
                                imageVector = Icons.Default.Notifications,
                                contentDescription = stringResource(R.string.allow_push)
                            )
                        }
                    }
                }
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
        ) {
            SearchBar(
                text = searchText,
                onTextChange = { viewModel.updateSearchText(it) }
            )
            
            when (countries) {
                is Loadable.NotRequested -> {
                    // This should trigger loading automatically
                }
                is Loadable.Loading -> {
                    if (countries.last != null) {
                        CountriesList(
                            countries = countries.last!!,
                            onCountryClick = onCountryClick
                        )
                        Box(
                            modifier = Modifier.fillMaxWidth(),
                            contentAlignment = Alignment.Center
                        ) {
                            CircularProgressIndicator(modifier = Modifier.padding(16.dp))
                        }
                    } else {
                        LoadingIndicator()
                    }
                }
                is Loadable.Loaded -> {
                    CountriesList(
                        countries = countries.value,
                        onCountryClick = onCountryClick
                    )
                }
                is Loadable.Failed -> {
                    ErrorView(
                        error = countries.error,
                        onRetry = { viewModel.updateSearchText(searchText) }
                    )
                }
            }
        }
    }
}

@Composable
private fun CountriesList(
    countries: List<Country>,
    onCountryClick: (Country) -> Unit
) {
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        items(countries) { country ->
            CountryCard(
                country = country,
                onClick = { onCountryClick(country) }
            )
        }
    }
}
