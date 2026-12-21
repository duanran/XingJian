import SwiftUI

@main
struct XingJianApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
            }
            .tint(StarStyle.accent)
            .preferredColorScheme(.light)
        }
    }
}
