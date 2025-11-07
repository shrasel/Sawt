//
//  CarPlaySceneDelegate.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import CarPlay
import UIKit

/// Manages CarPlay interface and templates
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    
    var interfaceController: CPInterfaceController?
    private let apiService = QuranAPIService.shared
    private let audioPlayer = AudioPlayerManager.shared
    
    // MARK: - Scene Lifecycle
    
    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController
        
        print("🚗 CarPlay connected!")
        print("🚗 Interface controller: \(interfaceController)")
        
        // Setup root template immediately (synchronous)
        let rootTemplate = createRootTemplate()
        
        // Set Now Playing template as root for audio apps
        let nowPlayingTemplate = CPNowPlayingTemplate.shared
        
        // Configure Now Playing buttons
        configureNowPlayingButtons(for: nowPlayingTemplate)
        
        // Create tab bar with Quran list and Now Playing
        let tabBarTemplate = CPTabBarTemplate(templates: [rootTemplate, nowPlayingTemplate])
        
        interfaceController.setRootTemplate(tabBarTemplate, animated: true) { success, error in
            if let error = error {
                print("❌ CarPlay root template error: \(error.localizedDescription)")
            } else {
                print("✅ CarPlay connected successfully with Now Playing")
            }
        }
    }
}

// MARK: - Scene Disconnect (in extension to silence warning)
extension CarPlaySceneDelegate {
    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnect interfaceController: CPInterfaceController
    ) {
        print("🔌 CarPlay disconnected")
        self.interfaceController = nil
    }
}

// MARK: - Template Creation
extension CarPlaySceneDelegate {
    
    func createRootTemplate() -> CPListTemplate {
        print("🚗 Creating CarPlay root template...")
        
        let quranItem = CPListItem(
            text: "Quran",
            detailText: "Browse Surahs"
        )
        quranItem.handler = { [weak self] item, completion in
            print("📖 Quran selected in CarPlay")
            self?.showSurahList()
            completion()
        }
        
        let bookmarksItem = CPListItem(
            text: "Bookmarks",
            detailText: "Saved Ayahs"
        )
        bookmarksItem.handler = { [weak self] item, completion in
            print("🔖 Bookmarks selected in CarPlay")
            self?.showBookmarks()
            completion()
        }
        
        let section = CPListSection(items: [quranItem, bookmarksItem])
        
        let template = CPListTemplate(title: "Sawt", sections: [section])
        
        // Add tab icon for Quran
        template.tabTitle = "Library"
        template.tabImage = UIImage(systemName: "books.vertical")
        
        return template
    }
    
    func configureNowPlayingButtons(for template: CPNowPlayingTemplate) {
        // Playback rate button
        let playbackRateButton = CPNowPlayingPlaybackRateButton { [weak self] button in
            guard let self = self else { return }
            
            // Cycle through playback rates: 1.0 -> 1.25 -> 1.5 -> 0.75 -> 1.0
            let currentRate = self.audioPlayer.playbackRate
            let newRate: Float
            
            switch currentRate {
            case 1.0:
                newRate = 1.25
            case 1.25:
                newRate = 1.5
            case 1.5:
                newRate = 0.75
            default:
                newRate = 1.0
            }
            
            self.audioPlayer.setPlaybackRate(newRate)
            print("⚡ Playback rate changed to \(newRate)x")
        }
        
        // Repeat button
        let repeatButton = CPNowPlayingRepeatButton { [weak self] button in
            self?.audioPlayer.toggleLoop()
            let isLooping = self?.audioPlayer.isLooping ?? false
            print("🔁 Repeat \(isLooping ? "enabled" : "disabled")")
        }
        
        // Add buttons to Now Playing template
        template.updateNowPlayingButtons([playbackRateButton, repeatButton])
    }
    
    func showSurahList() {
        Task {
            do {
                print("📚 Loading surahs for CarPlay...")
                let surahs = try await apiService.fetchSurahs()
                print("✅ Loaded \(surahs.count) surahs for CarPlay")
                
                await MainActor.run {
                    let items = surahs.map { surah -> CPListItem in
                        let item = CPListItem(
                            text: surah.englishName,
                            detailText: "\(surah.numberOfAyahs) verses"
                        )
                        item.handler = { [weak self] _, completion in
                            self?.showAyahList(for: surah)
                            completion()
                        }
                        return item
                    }
                    
                    let section = CPListSection(items: items)
                    let template = CPListTemplate(title: "Surahs", sections: [section])
                    
                    interfaceController?.pushTemplate(template, animated: true, completion: nil)
                }
            } catch {
                print("❌ Failed to load surahs for CarPlay: \(error)")
            }
        }
    }
    
    func showAyahList(for surah: Surah) {
        Task {
            do {
                let data = try await apiService.fetchSurahWithAudio(
                    surahNumber: surah.id,
                    reciter: Reciter.default.identifier
                )
                
                await MainActor.run {
                    let items = data.ayahs.map { ayah -> CPListItem in
                        let item = CPListItem(
                            text: "Ayah \(ayah.numberInSurah)",
                            detailText: ayah.text.prefix(50) + "..."
                        )
                        item.handler = { [weak self] _, completion in
                            Task {
                                await self?.playAyah(ayah, from: data)
                                completion()
                            }
                        }
                        return item
                    }
                    
                    let section = CPListSection(items: items)
                    let template = CPListTemplate(title: surah.englishName, sections: [section])
                    
                    interfaceController?.pushTemplate(template, animated: true, completion: nil)
                }
            } catch {
                print("❌ Failed to load ayahs for CarPlay: \(error)")
            }
        }
    }
    
    func playAyah(_ ayah: AudioAyah, from surah: AudioEditionData) async {
        print("▶️ Playing ayah \(ayah.numberInSurah) in CarPlay")
        await audioPlayer.loadSurah(surah, startingAyah: ayah.numberInSurah)
    }
    
    func showBookmarks() {
        print("🔖 Loading bookmarks for CarPlay...")
        let bookmarks = PersistenceController.shared.fetchAllBookmarks()
        print("✅ Found \(bookmarks.count) bookmarks")
        
        let items = bookmarks.map { bookmark -> CPListItem in
            let item = CPListItem(
                text: "Surah \(bookmark.surahNumber)",
                detailText: "Ayah \(bookmark.ayahNumber)"
            )
            item.handler = { [weak self] _, completion in
                Task {
                    await self?.playBookmarkedAyah(
                        surahNumber: Int(bookmark.surahNumber),
                        ayahNumber: Int(bookmark.ayahNumber)
                    )
                    completion()
                }
            }
            return item
        }
        
        let section = CPListSection(items: items)
        let template = CPListTemplate(title: "Bookmarks", sections: [section])
        
        interfaceController?.pushTemplate(template, animated: true, completion: nil)
    }
    
    func playBookmarkedAyah(surahNumber: Int, ayahNumber: Int) async {
        do {
            let data = try await apiService.fetchSurahWithAudio(
                surahNumber: surahNumber,
                reciter: Reciter.default.identifier
            )
            await audioPlayer.loadSurah(data, startingAyah: ayahNumber)
        } catch {
            print("Failed to play bookmarked ayah: \(error)")
        }
    }
}
