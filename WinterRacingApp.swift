import SwiftUI
import UIKit

@main
struct WinterRacingApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var settings = GameSettings()
    @Environment(\.scenePhase) private var scenePhase
    var body: some Scene {
        WindowGroup { MainMenuView().environmentObject(settings).onChange(of: scenePhase) { phase in if phase != .active { SoundManager.shared.pause() } } }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { .landscape }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool { UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation"); return true }
}
