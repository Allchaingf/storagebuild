import SwiftUI
import UIKit

@main
struct StorageBuildApp: App {
    @StateObject private var vm       = AppViewModel()
    @StateObject private var settings = AppSettings()

    init() {
        UITextView.appearance().backgroundColor = .clear
        UITextView.appearance().textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .environmentObject(settings)
                .preferredColorScheme(settings.colorScheme)
        }
    }
}
