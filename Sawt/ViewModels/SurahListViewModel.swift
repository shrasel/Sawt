//
//  SurahListViewModel.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation
import Combine

@MainActor
class SurahListViewModel: ObservableObject {
    
    @Published private(set) var surahs: [Surah] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    
    private let apiService = QuranAPIService.shared
    
    func loadSurahs() async {
        isLoading = true
        error = nil
        
        do {
            surahs = try await apiService.fetchSurahs()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}
