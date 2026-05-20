import SwiftUI

@main
struct KantanManpokeiApp: App {
    @StateObject private var pedometer = PedometerManager()
    @StateObject private var adMob = AdMobManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(pedometer)
                .onAppear { adMob.configure() }
        }
    }
}
