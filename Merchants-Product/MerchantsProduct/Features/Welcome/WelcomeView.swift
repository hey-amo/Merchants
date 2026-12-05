import MerchantsGame
import SwiftUI

struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Merchants")
                .font(.largeTitle.bold())

            Text("A game for \(PlayerCount.range.lowerBound) to \(PlayerCount.range.upperBound) players.")
                .foregroundStyle(.secondary)

            Text("Game setup is coming soon.")
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    WelcomeView()
}
