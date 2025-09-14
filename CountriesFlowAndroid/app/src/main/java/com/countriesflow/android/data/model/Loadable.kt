package com.countriesflow.android.data.model

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

sealed class Loadable<T> {
    object NotRequested : Loadable<Nothing>()
    data class Loading<T>(val last: T? = null) : Loadable<T>()
    data class Loaded<T>(val value: T) : Loadable<T>()
    data class Failed<T>(val error: Throwable) : Loadable<T>()
    
    val value: T?
        get() = when (this) {
            is Loaded -> value
            is Loading -> last
            else -> null
        }
    
    val error: Throwable?
        get() = when (this) {
            is Failed -> error
            else -> null
        }
    
    val isLoading: Boolean
        get() = this is Loading
    
    val isLoaded: Boolean
        get() = this is Loaded
    
    val isFailed: Boolean
        get() = this is Failed
    
    fun <R> map(transform: (T) -> R): Loadable<R> {
        return when (this) {
            is NotRequested -> NotRequested
            is Loading -> Loading(last?.let(transform))
            is Loaded -> Loaded(transform(value))
            is Failed -> Failed(error)
        }
    }
}

typealias LoadableStateFlow<T> = StateFlow<Loadable<T>>
typealias MutableLoadableStateFlow<T> = MutableStateFlow<Loadable<T>>

fun <T> MutableStateFlow<Loadable<T>>.setLoading() {
    value = Loadable.Loading(value.value)
}

fun <T> MutableStateFlow<Loadable<T>>.setLoaded(data: T) {
    value = Loadable.Loaded(data)
}

fun <T> MutableStateFlow<Loadable<T>>.setFailed(error: Throwable) {
    value = Loadable.Failed(error)
}

fun <T> MutableStateFlow<Loadable<T>>.setNotRequested() {
    value = Loadable.NotRequested
}
