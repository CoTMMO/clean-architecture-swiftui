package com.countriesflow.android.presentation.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil.compose.AsyncImage
import com.countriesflow.android.R
import com.countriesflow.android.analytics.FirebaseTracker
import com.countriesflow.android.data.model.Country
import com.countriesflow.android.data.model.CountryDetails
import com.countriesflow.android.data.model.Loadable
import com.countriesflow.android.presentation.ui.components.*
import com.countriesflow.android.presentation.viewmodel.CountryDetailsViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CountryDetailsScreen(
    country: Country,
    onBackClick: () -> Unit,
    onNeighborClick: (Country) -> Unit,
    viewModel: CountryDetailsViewModel = hiltViewModel()
) {
    val details by viewModel.details.collectAsStateWithLifecycle()
    val showDetailsSheet by viewModel.showDetailsSheet.collectAsStateWithLifecycle()
    
    // Track screen view
    val firebaseTracker = remember { FirebaseTracker(LocalContext.current) }
    LaunchedEffect(Unit) {
        firebaseTracker.trackScreenView("country_details")
    }
    
    LaunchedEffect(country) {
        viewModel.loadCountryDetails(country)
    }
    
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(country.name) },
                navigationIcon = {
                    IconButton(onClick = onBackClick) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Back"
                        )
                    }
                }
            )
        }
    ) { paddingValues ->
        when (details) {
            is Loadable.NotRequested -> {
                // Loading will start automatically
            }
            is Loadable.Loading -> {
                LoadingIndicator()
            }
            is Loadable.Loaded -> {
                CountryDetailsContent(
                    country = country,
                    details = details.value,
                    onNeighborClick = onNeighborClick,
                    onFlagClick = { viewModel.showCountryDetailsSheet() },
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(paddingValues)
                )
            }
            is Loadable.Failed -> {
                ErrorView(
                    error = details.error,
                    onRetry = { viewModel.loadCountryDetails(country) }
                )
            }
        }
    }
    
    if (showDetailsSheet) {
        ModalDetailsSheet(
            country = country,
            onDismiss = { viewModel.hideCountryDetailsSheet() }
        )
    }
}

@Composable
private fun CountryDetailsContent(
    country: Country,
    details: CountryDetails,
    onNeighborClick: (Country) -> Unit,
    onFlagClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    LazyColumn(
        modifier = modifier.padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        item {
            // Flag
            country.getFlagUrl()?.let { flagUrl ->
                Box(
                    modifier = Modifier.fillMaxWidth(),
                    contentAlignment = Alignment.Center
                ) {
                    AsyncImage(
                        model = flagUrl,
                        contentDescription = "Country flag",
                        modifier = Modifier
                            .size(120.dp, 80.dp)
                            .aspectRatio(3f / 2f),
                        contentScale = ContentScale.Fit
                    )
                }
            }
        }
        
        item {
            // Basic Info
            Card {
                Column(
                    modifier = Modifier.padding(16.dp)
                ) {
                    Text(
                        text = stringResource(R.string.basic_info),
                        style = MaterialTheme.typography.titleMedium
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    DetailRow(
                        leftLabel = country.alpha3Code,
                        rightLabel = stringResource(R.string.code)
                    )
                    DetailRow(
                        leftLabel = country.population.toString(),
                        rightLabel = stringResource(R.string.population)
                    )
                    DetailRow(
                        leftLabel = details.capital,
                        rightLabel = stringResource(R.string.capital)
                    )
                }
            }
        }
        
        if (details.currencies.isNotEmpty()) {
            item {
                // Currencies
                Card {
                    Column(
                        modifier = Modifier.padding(16.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.currencies),
                            style = MaterialTheme.typography.titleMedium
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        details.currencies.forEach { currency ->
                            DetailRow(
                                leftLabel = currency.title,
                                rightLabel = currency.code
                            )
                        }
                    }
                }
            }
        }
        
        if (details.neighbors.isNotEmpty()) {
            item {
                // Neighboring Countries
                Card {
                    Column(
                        modifier = Modifier.padding(16.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.neighboring_countries),
                            style = MaterialTheme.typography.titleMedium
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        details.neighbors.forEach { neighbor ->
                            TextButton(
                                onClick = { onNeighborClick(neighbor) },
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(
                                    text = neighbor.name,
                                    modifier = Modifier.fillMaxWidth(),
                                    style = MaterialTheme.typography.bodyLarge
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ModalDetailsSheet(
    country: Country,
    onDismiss: () -> Unit
) {
    // This would be a modal sheet showing country details
    // For now, we'll just show a simple dialog
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(country.name) },
        text = { Text("Country details modal") },
        confirmButton = {
            TextButton(onClick = onDismiss) {
                Text("Close")
            }
        }
    )
}
