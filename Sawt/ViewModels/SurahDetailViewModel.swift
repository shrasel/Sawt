//
//  SurahDetailViewModel.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation
import Combine

@MainActor
class SurahDetailViewModel: ObservableObject {
    
    let surah: Surah
    
    @Published private(set) var ayahs: [AudioAyah] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    @Published var selectedReciter = Reciter.default
    @Published var showTranslation = false
    
    private let apiService = QuranAPIService.shared
    private let audioPlayer = AudioPlayerManager.shared
    
    // Track if we've already loaded to prevent duplicate calls
    private var hasLoaded = false
    private var currentReciterIdentifier = ""
    
    init(surah: Surah) {
        self.surah = surah
        self.currentReciterIdentifier = Reciter.default.identifier
    }
    
    func loadSurahDetail() async {
        // Skip if already loaded with same reciter
        guard !hasLoaded || currentReciterIdentifier != selectedReciter.identifier else {
            return
        }
        
        isLoading = true
        error = nil
        currentReciterIdentifier = selectedReciter.identifier
        
        do {
            let data = try await apiService.fetchSurahWithAudio(
                surahNumber: surah.id,
                reciter: selectedReciter.identifier
            )
            ayahs = data.ayahs
            hasLoaded = true
        } catch {
            self.error = error.localizedDescription
            hasLoaded = false
        }
        
        isLoading = false
    }
    
    func playAyah(_ ayah: AudioAyah) async {
        // Load full surah into player if not already loaded
        if audioPlayer.currentSurah?.number != surah.id {
            do {
                let data = try await apiService.fetchSurahWithAudio(
                    surahNumber: surah.id,
                    reciter: selectedReciter.identifier
                )
                await audioPlayer.loadSurah(data, startingAyah: ayah.numberInSurah)
            } catch {
                self.error = error.localizedDescription
            }
        } else {
            // Just play the selected ayah - instant!
            await audioPlayer.playAyah(ayah)
        }
    }
}
