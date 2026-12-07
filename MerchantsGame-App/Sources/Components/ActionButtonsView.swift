import SwiftUI
import MerchantsGame

/// Displays legal game actions as interactive buttons.
struct ActionButtonsView: View {
    @EnvironmentObject var viewModel: GameViewModel
    let actions: [GameAction]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Actions")
                .font(.headline)
                .padding(.horizontal)

            if viewModel.isProcessing {
                ProgressView(viewModel.isBotTurn ? "Bot is playing…" : "Updating game…")
                    .padding()
            } else if actions.isEmpty {
                Text("No legal actions available")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding()
                Button("Retry") { Task { await viewModel.retry() } }
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(actions.indices, id: \.self) { idx in
                        Button(action: {
                            Task {
                                await viewModel.sendAction(actions[idx])
                            }
                        }) {
                            Text(actionDescription(actions[idx]))
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .disabled(viewModel.isProcessing || viewModel.isBotTurn)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .padding()
    }

    /// Returns a human-readable description of a game action.
    private func actionDescription(_ action: GameAction) -> String {
        switch action {
        case .passPlanning:
            return "Pass Planning"
        case .endPlanning:
            return "End Planning"
        case .exchangeCube(let ship, let cubeIndex, let good):
            return "Exchange ship \(ship + 1), cube \(cubeIndex + 1) for \(good.description)"
        case .buySpecialCard(let kind, let goods):
            let cargo = goods.map(\.description).joined(separator: ", ")
            return "Buy \(String(describing: kind))\(cargo.isEmpty ? "" : " with \(cargo)")"
        case .deliverCards(let placements):
            return "Deliver " + placements.map { "\($0.card.good.description) to slot \($0.slot + 1)" }.joined(separator: ", ")
        case .drawCards:
            return "Draw 2"
        case .skipTrading:
            return "Skip Trading"
        case .draftCube:
            return "Draft Cube"
        @unknown default:
            return "Unknown Action"
        }
    }
}

#Preview {
    ActionButtonsView(actions: [
        .passPlanning,
        .endPlanning
    ])
    .environmentObject(GameViewModel())
}
