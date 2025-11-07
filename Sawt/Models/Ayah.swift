//
//  Ayah.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import Foundation

/// Represents a verse (Ayah) of the Quran
struct Ayah: Identifiable, Codable, Hashable {
    let number: Int // Global ayah number (1-6236)
    let numberInSurah: Int
    let text: String
    let surah: SurahReference
    let audioURL: String?
    
    var id: Int { number }
    
    struct SurahReference: Codable, Hashable {
        let number: Int
        let name: String
        let englishName: String
    }
    
    enum CodingKeys: String, CodingKey {
        case number
        case numberInSurah
        case text
        case surah
        case audioURL = "audio"
    }
}

/// Ayah with audio included (from audio edition endpoint)
struct AudioAyah: Codable, Equatable, Hashable {
    let number: Int
    let audio: String
    let audioSecondary: [String]
    let text: String
    let numberInSurah: Int
    let juz: Int
    let manzil: Int
    let page: Int
    let ruku: Int
    let hizbQuarter: Int
    let sajda: Bool
}

/// Response for ayah with audio
struct AudioEditionResponse: Codable {
    let code: Int
    let status: String
    let data: AudioEditionData
}

struct AudioEditionData: Codable {
    let number: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let revelationType: String
    let numberOfAyahs: Int
    let ayahs: [AudioAyah]
    let edition: Edition
}

struct Edition: Codable {
    let identifier: String
    let language: String
    let name: String
    let englishName: String
    let format: String
    let type: String
}
