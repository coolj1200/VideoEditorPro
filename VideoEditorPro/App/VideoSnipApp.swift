import SwiftUI

@main
struct VideoSnipApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .appEnvironment(environment)
                .preferredColorScheme(nil)
        }
    }
}
