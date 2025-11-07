//
//  SurahListView.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// Clean list of Surahs with search and filter
struct SurahListView: View {
    
    @StateObject private var viewModel = SurahListViewModel()
    @EnvironmentObject private var audioPlayer: AudioPlayerManager
    @State private var searchText = ""
    @State private var selectedFilter: RevelationType? = nil
    
    enum RevelationType: String, CaseIterable {
        case meccan = "Meccan"
        case medinan = "Medinan"
    }
    
    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(Theme.Colors.accent)
            } else if let error = viewModel.error {
                errorView(message: error)
            } else {
                surahList
            }
        }
        .navigationTitle("Surahs")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Search")
        .task {
            await viewModel.loadSurahs()
        }
        .overlay(alignment: .bottom) {
            MiniPlayerView()
                .environmentObject(audioPlayer)
        }
    }
    
    private var surahList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Filter Chips
                filterChips
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm)
                
                // Surah Rows
                ForEach(filteredSurahs) { surah in
                    NavigationLink(destination: SurahDetailView(surah: surah)) {
                        SurahRow(surah: surah)
                    }
                    .buttonStyle(.plain)
                    
                    if surah.id < filteredSurahs.last?.id ?? 0 {
                        Divider()
                            .background(Theme.Colors.stroke)
                            .padding(.leading, 68)
                    }
                }
                
                // Bottom spacing for mini player
                if audioPlayer.currentSurah != nil {
                    Color.clear.frame(height: 80)
                }
            }
        }
    }
    
    private var filterChips: some View {
        HStack(spacing: Theme.Spacing.sm) {
            FilterChip(
                title: "All",
                isSelected: selectedFilter == nil,
                action: { selectedFilter = nil }
            )
            
            FilterChip(
                title: "Meccan",
                isSelected: selectedFilter == .meccan,
                action: { selectedFilter = .meccan }
            )
            
            FilterChip(
                title: "Medinan",
                isSelected: selectedFilter == .medinan,
                action: { selectedFilter = .medinan }
            )
            
            Spacer()
        }
    }
    
    private var filteredSurahs: [Surah] {
        var surahs = viewModel.surahs
        
        // Apply revelation type filter
        if let filter = selectedFilter {
            surahs = surahs.filter { surah in
                surah.revelationType.rawValue.lowercased() == filter.rawValue.lowercased()
            }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            surahs = surahs.filter { surah in
                surah.englishName.localizedCaseInsensitiveContains(searchText) ||
                surah.name.localizedCaseInsensitiveContains(searchText) ||
                surah.englishNameTranslation.localizedCaseInsensitiveContains(searchText) ||
                String(surah.id).contains(searchText)
            }
        }
        
        return surahs
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.secondaryText)
            
            Text("Something went wrong")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)
            
            Text(message)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
            
            Button {
                Task { await viewModel.loadSurahs() }
            } label: {
                Text("Retry")
                    .font(Theme.Typography.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Theme.Colors.accent)
                    .cornerRadius(Theme.CornerRadius.md)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Surah Row
struct SurahRow: View {
    let surah: Surah
    
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Number Badge
            Text("\(surah.id)")
                .font(Theme.Typography.headline)
                .foregroundColor(Theme.Colors.primaryText)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Theme.Colors.accentLight)
                )
            
            // Surah Info
            VStack(alignment: .leading, spacing: 4) {
                // Arabic & English Name
                HStack {
                    Text(surah.englishName)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                    
                    Spacer()
                    
                    Text(surah.name)
                        .font(Theme.Typography.arabicCaption)
                        .foregroundColor(Theme.Colors.primaryText)
                }
                
                // Translation & Metadata
                Text(surah.englishNameTranslation)
                    .font(Theme.Typography.footnote)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.Colors.secondaryText.opacity(0.4))
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityLabel("Surah \(surah.id), \(surah.englishName), \(surah.englishNameTranslation)")
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typography.subheadline)
                .foregroundColor(isSelected ? .white : Theme.Colors.primaryText)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(
                    Capsule()
                        .fill(isSelected ? Theme.Colors.accent : Theme.Colors.cardBackground)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : Theme.Colors.stroke, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Modern Surah Card (2 Column Layout - Legacy)
private struct ModernSurahCard: View {
    let surah: Surah
    
    var body: some View {
        HStack(spacing: 16) {
            // LEFT COLUMN: English Info with Surah Number
            VStack(alignment: .leading, spacing: 6) {
                // Surah number integrated into text
                Text("Surah \(surah.id)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.4, green: 0.7, blue: 1.0), Color(red: 0.6, green: 0.8, blue: 1.0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .textCase(.uppercase)
                    .tracking(0.5)
                
                Text(surah.englishName)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                
                Text(surah.englishNameTranslation)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))
                
                // Metadata
                HStack(spacing: 8) {
                    Label("\(surah.numberOfAyahs)", systemImage: "book.closed")
                        .font(.system(size: 11, weight: .medium))
                    
                    Text("•")
                    
                    Text(surah.revelationType.rawValue.capitalized)
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(.white.opacity(0.5))
            }
            
            Spacer()
            
            // RIGHT COLUMN: Arabic Name
            VStack(alignment: .trailing, spacing: 8) {
                Text(surah.name)
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.8, blue: 0.4), Color(red: 1.0, green: 0.9, blue: 0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: Color(red: 1.0, green: 0.8, blue: 0.4).opacity(0.3), radius: 8, x: 0, y: 2)
                
                // Decorative icon
                Image(systemName: "book.pages")
                    .font(.system(size: 16))
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
        .padding(20)
        .background(
            ZStack {
                // Card background with glass effect
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
                                Color.white.opacity(0.04)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Border
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                
                // Subtle glow effect
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.05),
                                Color.clear
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
            }
        )
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Surah \(surah.id), \(surah.englishName), \(surah.englishNameTranslation), \(surah.numberOfAyahs) verses")
    }
}

#Preview {
    NavigationStack {
        SurahListView()
            .environmentObject(AudioPlayerManager.shared)
    }
}
