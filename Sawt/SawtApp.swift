//
//  SawtApp.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI
import CoreData
import CarPlay
import AVFoundation

@main
struct SawtApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var audioPlayer = AudioPlayerManager.shared
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioPlayer)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

// AppDelegate to handle CarPlay scene configuration
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        
        print("🔧 Configuring scene for role: \(connectingSceneSession.role.rawValue)")
        
        // Check if this is a CarPlay scene
        if connectingSceneSession.role == .carTemplateApplication {
            print("🚗 Creating CarPlay scene configuration")
            let config = UISceneConfiguration(
                name: "CarPlay Configuration",
                sessionRole: .carTemplateApplication
            )
            config.delegateClass = CarPlaySceneDelegate.self
            return config
        }
        
        // Default window scene for iPhone/iPad
        print("📱 Creating default window scene configuration")
        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: .windowApplication
        )
    }
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        print("🚀 App launching...")
        
        // Configure audio session for background playback and CarPlay
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.allowBluetoothA2DP, .allowAirPlay]
            )
            try session.setActive(true)
            print("✅ App audio session configured for background playback and CarPlay")
        } catch {
            print("❌ Failed to configure audio session: \(error)")
        }
        
        return true
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        print("📵 App will resign active - audio should continue in background")
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        print("🌙 App entered background - audio session should remain active")
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        print("☀️ App will enter foreground")
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("✅ App became active")
        // Reactivate audio session if needed
        do {
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("⚠️ Could not reactivate audio session: \(error)")
        }
    }
}
