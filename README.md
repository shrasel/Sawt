# Sawt - Quran Audio App

A minimal, elegant, production-ready iPhone/iPad app for listening to the Quran phrase-by-phrase (ayah-by-ayah) with full CarPlay integration.

## 🎯 Features

### MVP (Iteration 1) - ✅ Complete
- **Home Screen**: Three elegant options - Quran, Dua (coming soon), Adhan (coming soon)
- **Quran Playback**:
  - Browse all 114 Surahs with search
  - Ayah-by-ayah playback
  - Play/Pause, Previous/Next controls
  - Loop single ayah
  - Playback speed control (0.75x - 1.5x)
  - Multiple reciters (Mishary Alafasy, Abdul Basit, Al-Hussary, Al-Minshawi, Al-Sudais)
  - Offline audio caching with LRU eviction
  - Bookmark ayahs
  - Beautiful Arabic typography
- **CarPlay Integration**:
  - Full navigation support
  - Now Playing integration
  - Steering wheel controls
  - Safe, driver-focused UI
- **Accessibility**:
  - VoiceOver support
  - Dynamic Type
  - High-contrast mode
  - Large touch targets (60-80pt)

## 🏗️ Architecture

### Tech Stack
- **Language**: Swift
- **Framework**: SwiftUI
- **Minimum iOS**: 15+
- **Audio**: AVFoundation (AVPlayer)
- **Persistence**: Core Data
- **API**: Al-Quran Cloud (https://api.alquran.cloud)
- **CarPlay**: CarPlay framework

### Project Structure
```
Sawt/
├── Models/
│   ├── Surah.swift                 # Surah data model
│   ├── Ayah.swift                  # Ayah data model
│   ├── Reciter.swift               # Reciter definitions
│   └── Sawt.xcdatamodeld/          # Core Data schema
├── Services/
│   ├── QuranAPIService.swift       # API client (async/await)
│   ├── AudioPlayerManager.swift    # Audio playback + CarPlay
│   ├── AudioCacheManager.swift     # LRU audio cache
│   └── PersistenceController.swift # Core Data operations
├── Views/
│   ├── HomeView.swift              # Entry screen
│   ├── SurahListView.swift         # Surah browser
│   └── SurahDetailView.swift       # Ayah playback
├── ViewModels/
│   ├── SurahListViewModel.swift
│   └── SurahDetailViewModel.swift
├── Design/
│   └── Theme.swift                 # Design system
├── CarPlay/
│   └── CarPlaySceneDelegate.swift  # CarPlay interface
└── SawtApp.swift                   # App entry point
```

## 📋 Setup Instructions

### 1. Required: Update Info.plist

Add these keys to your `Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>

<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <false/>
</dict>
```

### 2. Required: Add CarPlay Entitlement

Create a file `Sawt/Sawt.entitlements`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.carplay-audio</key>
    <true/>
</dict>
</plist>
```

### 3. Required: Configure Xcode Project

1. Open `Sawt.xcodeproj` in Xcode
2. Select the Sawt target → **Signing & Capabilities**
3. Add capability: **Background Modes** → Enable "Audio, AirPlay, and Picture in Picture"
4. Under **Signing & Capabilities**, click **+ Capability** → **CarPlay**
5. In Build Settings, set **Code Signing Entitlements** to `Sawt/Sawt.entitlements`

### 4. Optional: Configure CarPlay Scene

Add to your `Info.plist`:

```xml
<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <false/>
    <key>UISceneConfigurations</key>
    <dict>
        <key>CPTemplateApplicationSceneSessionRoleApplication</key>
        <array>
            <dict>
                <key>UISceneClassName</key>
                <string>CPTemplateApplicationScene</string>
                <key>UISceneConfigurationName</key>
                <string>CarPlay Configuration</string>
                <key>UISceneDelegateClassName</key>
                <string>$(PRODUCT_MODULE_NAME).CarPlaySceneDelegate</string>
            </dict>
        </array>
    </dict>
</dict>
```

## 🚀 Running the App

### On iPhone/iPad Simulator
1. Open project in Xcode
2. Select iPhone or iPad simulator
3. Press ⌘R to build and run

### Testing CarPlay
1. In Simulator menu: **I/O** → **External Displays** → **CarPlay**
2. Audio controls will appear in CarPlay interface
3. Test with connected bluetooth in a real vehicle for full experience

## 🎨 Design System

### Colors
- **Charcoal**: Primary dark tone
- **Medium Gray**: Secondary elements
- **Off White**: Light backgrounds
- **Accent**: Muted teal (#4D999E)

### Typography
- **UI Text**: SF Pro (iOS default)
- **Arabic Text**: SF Pro with serif design
- **Sizes**: Dynamic Type compliant

### Spacing
- XS: 4pt, SM: 8pt, MD: 16pt, LG: 24pt, XL: 32pt, XXL: 48pt

## 📱 Key Features Explained

### Audio Caching
- Automatic caching of played ayahs
- 500MB max cache size
- LRU eviction policy
- Offline playback for cached ayahs
- Cache indicator in UI

### Background Audio
- Continues playing when app is backgrounded
- Lock screen controls
- Control Center integration
- CarPlay Now Playing

### Bookmarks
- Save any ayah for quick access
- Persistent storage via Core Data
- Access from main app and CarPlay

### Playback History
- Automatically tracks last played ayah
- Resume from where you left off
- Stored locally for privacy

## 🔒 Privacy & Security

- **No analytics** by default
- **No user tracking**
- All data stored locally on device
- API calls only for Quran content
- No personal data collected

## 📡 API Usage

### Al-Quran Cloud API
- Base URL: `https://api.alquran.cloud/v1`
- Endpoints:
  - `/surah` - List all surahs
  - `/surah/{number}/{edition}` - Get surah with audio
  - `/ayah/{number}/{edition}` - Get single ayah with audio

### Reciters Available
- Mishary Rashid Alafasy (`ar.alafasy`)
- Abdul Basit Abdul Samad (`ar.abdulbasitmurattal`)
- Mahmoud Khalil Al-Hussary (`ar.husary`)
- Mohamed Siddiq Al-Minshawi (`ar.minshawi`)
- Abdul Rahman Al-Sudais (`ar.abdurrahmaansudais`)

## 🧪 Testing Checklist

- [ ] All surahs load and display correctly
- [ ] Audio streams within 2 seconds on LTE
- [ ] Cached audio plays offline
- [ ] Play/pause/prev/next controls work
- [ ] Loop mode works correctly
- [ ] Playback speed changes work (0.75x - 1.5x)
- [ ] VoiceOver reads all UI elements
- [ ] Dynamic Type scales correctly
- [ ] CarPlay interface appears when connected
- [ ] Now Playing shows correct metadata
- [ ] Steering wheel controls work
- [ ] Bookmarks save and load
- [ ] App handles network errors gracefully
- [ ] Background audio continues when app backgrounded

## 🔮 Roadmap

### Iteration 2: Dua
- Daily duas with audio
- Favorites system
- Push notification reminders
- Translation support

### Iteration 3: Adhan
- Prayer time calculation
- Location-based times
- Adhan audio playback
- Notification scheduling

## 📄 License & Attribution

### Quran Text
- Arabic text is in the public domain

### Audio Recitations
- Verify license for each reciter before App Store submission
- Include attribution as required by reciter's license
- Al-Quran Cloud provides audio links; check their terms

### App Code
- [Your license here]

## 🤝 Contributing

This is a production app following Apple HIG and best practices. Contributions should:
- Follow Swift style guide
- Include accessibility features
- Maintain clean architecture
- Add tests for new features

## 📞 Support

For issues or questions, please [create an issue](https://github.com/yourusername/sawt/issues).

---

**Built with ❤️ following Steve Jobs' philosophy of simplicity and clarity.**
