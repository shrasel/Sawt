//
//  Surah.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation

/// Represents a chapter (Surah) of the Quran
struct Surah: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let numberOfAyahs: Int
    let revelationType: RevelationType
    
    enum RevelationType: String, Codable {
        case meccan = "Meccan"
        case medinan = "Medinan"
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "number"
        case name
        case englishName
        case englishNameTranslation
        case numberOfAyahs
        case revelationType
    }
}

// MARK: - API Response Models
struct SurahListResponse: Codable {
    let code: Int
    let status: String
    let data: [Surah]
}

struct SurahDetailResponse: Codable {
    let code: Int
    let status: String
    let data: SurahDetail
}

struct SurahDetail: Codable {
    let number: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let numberOfAyahs: Int
    let revelationType: String
    let ayahs: [Ayah]
}
