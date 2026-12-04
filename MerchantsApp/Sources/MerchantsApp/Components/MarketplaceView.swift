import SwiftUI
import MerchantsGame

/// Displays the marketplace with 6 slots for available goods cards.
struct MarketplaceView: View {
    let marketplace: Marketplace?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Marketplace")
                .font(.headline)
                .padding(.horizontal)

            HStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { slot in
                    VStack(spacing: 8) {
                        Text("Slot \(slot + 1)")
                            .font(.caption2)
                            .foregroundColor(.gray)

                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 60)
                            .overlay {
                                if marketplace != nil {
                                    // Display card count or placeholder
                                    Text("Card")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                } else {
                                    Text("—")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .padding()
    }
}

#Preview {
    MarketplaceView(marketplace: nil)
}
