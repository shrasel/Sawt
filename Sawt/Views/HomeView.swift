//
//  HomeView.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// Main entry point - displays three options: Quran, Dua, Adhan
struct HomeView: View {
    
    @State private var selectedTab: HomeTab? = nil
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    
    enum HomeTab {
        case quran
        case dua
        case adhan
    }
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let isLandscape = geometry.size.width > geometry.size.height
                
                ZStack {
                    // Full screen background
                    Theme.Colors.background
                        .ignoresSafeArea()
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            // Header
                            VStack(spacing: Theme.Spacing.xs) {
                                Text("Home")
                                    .font(Theme.Typography.display)
                                    .foregroundColor(Theme.Colors.primaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.top, isLandscape ? Theme.Spacing.md : Theme.Spacing.xl)
                            .padding(.bottom, isLandscape ? Theme.Spacing.lg : Theme.Spacing.xxl)
                            
                            // Main Options Grid - Adaptive Layout
                            if isLandscape {
                                // Landscape: All three in a row
                                HStack(spacing: Theme.Spacing.md) {
                                    NavigationButton(
                                        icon: "book.closed.fill",
                                        title: "Quran",
                                        subtitle: nil,
                                        isEnabled: true,
                                        isCompact: true
                                    ) {
                                        selectedTab = .quran
                                    }
                                    
                                    NavigationButton(
                                        icon: "hands.sparkles.fill",
                                        title: "Dua",
                                        subtitle: nil,
                                        isEnabled: false,
                                        isCompact: true
                                    ) {
                                        selectedTab = .dua
                                    }
                                    
                                    NavigationButton(
                                        icon: "building.columns.fill",
                                        title: "Adhan",
                                        subtitle: nil,
                                        isEnabled: false,
                                        isCompact: true
                                    ) {
                                        selectedTab = .adhan
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.lg)
                            } else {
                                // Portrait: Original layout
                                VStack(spacing: Theme.Spacing.xl) {
                                    // Quran Card (Primary)
                                    NavigationButton(
                                        icon: "book.closed.fill",
                                        title: "Quran",
                                        subtitle: nil,
                                        isEnabled: true
                                    ) {
                                        selectedTab = .quran
                                    }
                                    
                                    // Dua and Adhan (Side by side)
                                    HStack(spacing: Theme.Spacing.md) {
                                        NavigationButton(
                                            icon: "hands.sparkles.fill",
                                            title: "Dua",
                                            subtitle: nil,
                                            isEnabled: false
                                        ) {
                                            selectedTab = .dua
                                        }
                                        
                                        NavigationButton(
                                            icon: "building.columns.fill",
                                            title: "Adhan",
                                            subtitle: nil,
                                            isEnabled: false
                                        ) {
                                            selectedTab = .adhan
                                        }
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.lg)
                            }
                            
                            Spacer(minLength: Theme.Spacing.xl)
                            
                            // Continue Listening (if active)
                            if audioPlayer.currentSurah != nil {
                                ContinueListeningCard()
                                    .padding(.horizontal, Theme.Spacing.lg)
                                    .padding(.bottom, Theme.Spacing.lg)
                            }
                            
                            // Bottom spacing for mini player
                            if audioPlayer.currentSurah != nil {
                                Color.clear.frame(height: 80)
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(item: $selectedTab) { tab in
                switch tab {
                case .quran:
                    SurahListView()
                case .dua:
                    ComingSoonView(feature: "Dua")
                case .adhan:
                    ComingSoonView(feature: "Adhan")
                }
            }
            .overlay(alignment: .bottom) {
                MiniPlayerView()
                    .environmentObject(audioPlayer)
            }
        }
    }
}

// MARK: - Navigation Button (Redesigned)
struct NavigationButton: View {
    let icon: String
    let title: String
    let subtitle: String?
    var isEnabled: Bool = true
    var isCompact: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: isCompact ? Theme.Spacing.sm : Theme.Spacing.md) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: isCompact ? 40 : 56, weight: .light))
                    .foregroundColor(isEnabled ? Theme.Colors.accent : Theme.Colors.secondaryText.opacity(0.4))
                    .frame(height: isCompact ? 50 : 72)
                
                // Title
                Text(title)
                    .font(isCompact ? Theme.Typography.subheadline : Theme.Typography.headline)
                    .foregroundColor(isEnabled ? Theme.Colors.primaryText : Theme.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, isCompact ? Theme.Spacing.md : Theme.Spacing.xl)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.lg)
            .shadow(
                color: isEnabled ? Theme.Elevation.medium.color : Theme.Elevation.low.color,
                radius: isEnabled ? Theme.Elevation.medium.radius : Theme.Elevation.low.radius,
                x: isEnabled ? Theme.Elevation.medium.x : Theme.Elevation.low.x,
                y: isEnabled ? Theme.Elevation.medium.y : Theme.Elevation.low.y
            )
        }
        .disabled(!isEnabled)
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(isEnabled ? "Double tap to open" : "Coming soon")
        .accessibilityAddTraits(isEnabled ? [.isButton] : [])
    }
}

// MARK: - Continue Listening Card
struct ContinueListeningCard: View {
    @EnvironmentObject var audioPlayer: AudioPlayerManager
    
    var body: some View {
        if let surah = audioPlayer.currentSurah, let ayah = audioPlayer.currentAyah {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Image(systemName: "play.circle.fill")
                        .foregroundColor(Theme.Colors.accent)
                        .font(.system(size: 16))
                    
                    Text("Quran")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                    
                    Spacer()
                }
                
                Text("\(surah.englishName)")
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text("Continue from Ayah \(ayah.numberInSurah)")
                    .font(Theme.Typography.footnote)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Colors.accentLight)
            .cornerRadius(Theme.CornerRadius.md)
        }
    }
}

// MARK: - Home Option Card (Legacy - kept for compatibility)
struct HomeOptionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var isEnabled: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(isEnabled ? color : Theme.Colors.mediumGray)
                    .frame(width: 70, height: 70)
                    .background(
                        Circle()
                            .fill(isEnabled ? color.opacity(0.15) : Theme.Colors.lightGray)
                    )
                
                // Text content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(Theme.Typography.title2)
                        .foregroundColor(Theme.Colors.primaryText)
                    
                    Text(subtitle)
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
                
                Spacer()
                
                // Chevron
                if isEnabled {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.Colors.mediumGray)
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(height: 100)
            .contentShape(Rectangle()) // Better tap area
            .background(Theme.Colors.secondaryBackground)
            .cornerRadius(Theme.CornerRadius.lg)
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        }
        .disabled(!isEnabled)
        .buttonStyle(.plain) // Instant tap response
        // Accessibility
        .accessibilityLabel("\(title). \(subtitle)")
        .accessibilityHint(isEnabled ? "Double tap to open" : "Coming soon")
        .accessibilityAddTraits(isEnabled ? [.isButton] : [])
    }
}

// MARK: - Coming Soon View
struct ComingSoonView: View {
    let feature: String
    
    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: Theme.Spacing.lg) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundColor(Theme.Colors.accent)
                
                Text("\(feature) Coming Soon")
                    .font(Theme.Typography.title1)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text("This feature is in development and will be available in a future update.")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.xl)
            }
        }
        .navigationTitle(feature)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    HomeView()
        .environmentObject(AudioPlayerManager.shared)
}
