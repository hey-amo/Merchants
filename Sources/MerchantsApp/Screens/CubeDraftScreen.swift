import SwiftUI
import MerchantsGame

/// Screen for the Cube Snake Draft phase where players select cubes to load onto their ships.
struct CubeDraftScreen: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var selectedGood: GoodType?
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text("Cube Snake Draft")
                .font(.title2)
                .fontWeight(.bold)

            // Current player display
            if let player = viewModel.currentPlayer {
                HStack {
                    Text("Current Player:")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Text(player.rawValue)
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            }

            // Available cubes section
            VStack(alignment: .leading, spacing: 12) {
                Text("Select a Cube to Draft:")
                    .font(.headline)

                if viewModel.legalActions.isEmpty && !isLoading {
                    Text("Loading available cubes...")
                        .font(.body)
                        .foregroundColor(.gray)
                        .padding()
                } else if isLoading {
                    ProgressView()
                        .padding()
                } else {
                    // Display cube options as buttons
                    VStack(spacing: 10) {
                        ForEach(GoodType.allCases, id: \.self) { good in
                            Button(action: {
                                draftCube(good)
                            }) {
                                HStack {
                                    Circle()
                                        .fill(colorForGood(good))
                                        .frame(width: 20, height: 20)

                                    Text("\(good.description) Cube")
                                        .font(.body)
                                        .foregroundColor(.primary)

                                    Spacer()

                                    if isLegalAction(for: good) {
                                        Image(systemName: "checkmark.circle")
                                            .foregroundColor(.green)
                                    } else {
                                        Image(systemName: "circle")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                            }
                            .disabled(!isLegalAction(for: good) || isLoading)
                            .opacity(isLegalAction(for: good) ? 1.0 : 0.5)
                        }
                    }
                }
            }
            .padding()

            Spacer()

            // Error display
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                    .padding()
            }
        }
        .padding()
    }

    // MARK: - Private Methods

    private func draftCube(_ good: GoodType) {
        isLoading = true
        Task {
            let action = GameAction.draftCube(good: good, ship: 0)
            await viewModel.sendAction(action)
            isLoading = false
        }
    }

    private func isLegalAction(for good: GoodType) -> Bool {
        viewModel.legalActions.contains { action in
            if case .draftCube(let actionGood, _) = action {
                return actionGood == good
            }
            return false
        }
    }

    private func colorForGood(_ good: GoodType) -> Color {
        switch good {
        case .sugar:
            return Color(red: 1.0, green: 0.8, blue: 0.8)
        case .indigo:
            return Color(red: 0.3, green: 0.3, blue: 0.8)
        case .spices:
            return Color(red: 0.8, green: 0.4, blue: 0.2)
        case .tea:
            return Color(red: 0.6, green: 0.8, blue: 0.4)
        case .silk:
            return Color(red: 0.9, green: 0.5, blue: 0.8)
        case .lumber:
            return Color(red: 0.6, green: 0.4, blue: 0.2)
        }
    }
}

// MARK: - GoodType Extension

extension GoodType {
    var description: String {
        switch self {
        case .sugar:
            return "Sugar"
        case .indigo:
            return "Indigo"
        case .spices:
            return "Spices"
        case .tea:
            return "Tea"
        case .silk:
            return "Silk"
        case .lumber:
            return "Lumber"
        }
    }
}

#Preview {
    CubeDraftScreen()
        .environmentObject(GameViewModel())
}
