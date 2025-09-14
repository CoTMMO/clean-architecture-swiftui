//
//  TabBarView.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI
import Combine

// MARK: - Tab Enum

enum Tab: String, CaseIterable, Identifiable {
    case countries = "Countries"
    case settings = "Settings"
    
    var id: String { rawValue }
    
    var title: String { rawValue }
    
    var iconName: String {
        switch self {
        case .countries:
            return "globe"
        case .settings:
            return "gear"
        }
    }
}

// MARK: - TabBarView

struct TabBarView: View {
    
    @ObservedObject private(set) var viewModel: ViewModel
    @Environment(\.locale) private var locale: Locale
    
    var body: some View {
        TabView(selection: $viewModel.selectedTab) {
            // Tab 1: Countries List
            CountriesList(viewModel: .init(container: viewModel.container))
                .tabItem {
                    Image(systemName: Tab.countries.iconName)
                    Text(Tab.countries.title)
                }
                .tag(Tab.countries)
            
            // Tab 2: Settings
            Settings(viewModel: .init(container: viewModel.container))
                .tabItem {
                    Image(systemName: Tab.settings.iconName)
                    Text(Tab.settings.title)
                }
                .tag(Tab.settings)
        }
        .accentColor(.blue)
        .onAppear {
            FirebaseTracker.shared.trackScreenView("tab_bar")
        }
    }
}

// MARK: - ViewModel

extension TabBarView {
    class ViewModel: ObservableObject {
        
        @Published var selectedTab: Tab = .countries
        
        let container: DIContainer
        private var cancelBag = CancelBag()
        
        init(container: DIContainer) {
            self.container = container
            
            // Sync with AppState
            cancelBag.collect {
                $selectedTab
                    .sink { [weak self] tab in
                        self?.container.appState[\.routing.selectedTab] = tab
                        FirebaseTracker.shared.trackTabSelection(tab: tab)
                    }
                
                container.appState.map(\.routing.selectedTab)
                    .removeDuplicates()
                    .weakAssign(to: \.selectedTab, on: self)
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct TabBarView_Previews: PreviewProvider {
    static var previews: some View {
        TabBarView(viewModel: .init(container: .preview))
    }
}
#endif
