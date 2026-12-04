import SwiftUI

/// Main app entry point for the Merchants board game on iOS.
@main
public struct MerchantsApp: App {
    @StateObject private var viewModel = GameViewModel()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
