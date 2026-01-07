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
            
            ScanTabView()
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }
                .tag(1)
            
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "sparkles")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(3)
        }
    }
}

// MARK: - Placeholder Views

/// Placeholder for Discover tab (AI insights)
struct DiscoverView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Insights Coming Soon", systemImage: "sparkles")
            } description: {
                Text("AI-powered wine insights and recommendations will appear here.")
            }
            .navigationTitle("Discover")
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

/// Wrapper for scan tab entry point
struct ScanTabView: View {
    @State private var showingScanner = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 80))
                    .foregroundStyle(.secondary)
                
                Text("Scan Wine Label")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Point your camera at a wine label to automatically identify and add it to your cellar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Button {
                    showingScanner = true
                } label: {
                    Label("Start Scanning", systemImage: "camera")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 40)
            }
            .navigationTitle("Scan")
            .sheet(isPresented: $showingScanner) {
                ScannerView { _ in
                    // Handle scan result
                }
            }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: Wine.self, inMemory: true)
}
