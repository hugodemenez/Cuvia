//
//  MainTabView.swift
//  Cuvia
//
//  Created by Hugo Demenez on 07/01/2026.
//

import SwiftUI
import SwiftData

/// Main tab navigation for the app
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CellarView()
                .tabItem {
                    Label("Cellar", systemImage: "wineglass")
                }
                .tag(0)
            
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "sparkles")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(2)
        }
    }
}

// MARK: - Placeholder Views

/// Discover tab for food-wine pairings
struct DiscoverView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Pairings Coming Soon", systemImage: "fork.knife")
            } description: {
                Text("Discover perfect food and wine pairings. AI-powered recommendations will help you find the ideal match for any meal.")
            }
            .navigationTitle("Pairings")
        }
    }
}

/// Placeholder for Profile tab
struct ProfileView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gear")
                    }
                }
                
                Section("Statistics") {
                    NavigationLink {
                        StatsView()
                    } label: {
                        Label("Collection Stats", systemImage: "chart.bar")
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: Wine.self, inMemory: true)
}
