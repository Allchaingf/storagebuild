import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var showSplash = true
    @State private var splashDone = false

    var body: some View {
        ZStack {
            if showSplash {
                SplashView(isVisible: $showSplash)
                    .zIndex(2)
                    .transition(.opacity)
            } else {
                if !settings.hasCompletedOnboarding {
                    OnboardingView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)))
                        .zIndex(1)
                } else {
                    MainTabView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)))
                        .zIndex(1)
                }
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: showSplash)
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: settings.hasCompletedOnboarding)
    }
}
