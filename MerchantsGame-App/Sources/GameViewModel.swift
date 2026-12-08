import Foundation
import SwiftUI
import MerchantsGame

/// Owns one session and serializes human and bot actions on the main actor.
@MainActor
public class GameViewModel: ObservableObject {
    private var coordinator: Coordinator?
    private var generation = UUID()
    private let strategist = AIStrategist(personality: .aggressive, logger: { _ in })
    @Published public private(set) var botSeats: Set<Int> = []
    @Published public private(set) var isProcessing = false
    @Published public private(set) var currentState: GameState?
    @Published public private(set) var currentPlayer: PlayerID?
    @Published public private(set) var legalActions: [GameAction] = []
    @Published public var errorMessage: String?
    @Published public private(set) var gamePhase: String = "Setup"
    @Published public private(set) var standings: Standings?

    public var currentSeat: Int? {
        guard let state = currentState, let player = currentPlayer else { return nil }
        return state.configuration.playerIDs.firstIndex(of: player)
    }

    public var isBotTurn: Bool {
        guard let seat = currentSeat else { return false }
        return botSeats.contains(seat)
    }

    public init() {}

    /// Bot seats are zero-based indices into the configured player order.
    public func startGame(playerCount: Int, botSeats: Set<Int> = []) async {
        resetGame()
        guard (2...4).contains(playerCount), botSeats.allSatisfy({ (0..<playerCount).contains($0) }) else {
            errorMessage = "Invalid player count or bot seats. Choose 2–4 players and valid seats."
            return
        }
        do {
            let newCoordinator = try Coordinator(playerCount: playerCount)
            await start(coordinator: newCoordinator, botSeats: botSeats)
        } catch {
            errorMessage = "Failed to start game: \(error)"
        }
    }

    // Allows deterministic session setup in behavioral tests.
    func startGame(configuration: GameConfiguration, botSeats: Set<Int> = []) async throws {
        resetGame()
        guard botSeats.allSatisfy({ configuration.playerIDs.indices.contains($0) }) else {
            errorMessage = "Invalid bot seats."
            return
        }
        await start(coordinator: try Coordinator(configuration: configuration), botSeats: botSeats)
    }

    private func start(coordinator: Coordinator, botSeats: Set<Int>) async {
        self.coordinator = coordinator
        self.botSeats = botSeats
        isProcessing = true
        let token = generation
        await advance(using: coordinator, token: token)
    }

    public func sendAction(_ action: GameAction) async {
        guard !isProcessing, !isBotTurn else { return }
        guard let coordinator, let player = currentPlayer else {
            errorMessage = "Game not ready."
            return
        }
        guard legalActions.contains(action) else {
            errorMessage = "That action is no longer available."
            return
        }
        isProcessing = true
        legalActions = []
        errorMessage = nil
        let token = generation
        do {
            try await coordinator.send(action, by: player)
            guard generation == token else { return }
            await advance(using: coordinator, token: token)
        } catch {
            guard generation == token else { return }
            errorMessage = "Action rejected: \(error)"
            await advance(using: coordinator, token: token, preservingError: true)
        }
    }

    /// Retry after a session or bot error without creating a new game.
    public func retry() async {
        guard !isProcessing, let coordinator else { return }
        isProcessing = true
        errorMessage = nil
        await advance(using: coordinator, token: generation)
    }

    private func advance(using coordinator: Coordinator, token: UUID, preservingError: Bool = false) async {
        defer { if generation == token { isProcessing = false } }
        do {
            var botActions = 0
            while true {
                let state = await coordinator.snapshot()
                guard generation == token else { return }
                currentState = state
                legalActions = []
                if state.ending.status == .finished {
                    currentPlayer = nil
                    gamePhase = "GameOver"
                    let result = try await coordinator.standings()
                    guard generation == token else { return }
                    standings = result
                    return
                }
                let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
                let player = state.configuration.playerIDs[seat]
                currentPlayer = player
                gamePhase = state.turn == nil ? "Draft" : "Play"
                let actions = try await coordinator.legalActions(for: player)
                guard generation == token else { return }
                guard !actions.isEmpty else {
                    errorMessage = "No legal actions available for \(player.rawValue)."
                    return
                }
                if !botSeats.contains(seat) {
                    legalActions = actions
                    if !preservingError { errorMessage = nil }
                    return
                }
                // Avoid an unbounded loop if a strategy or engine fails to make progress.
                guard botActions < 1000 else {
                    errorMessage = "Bot action limit reached. Retry to continue."
                    return
                }
                let action: GameAction
                if state.turn == nil {
                    action = actions[0]
                } else {
                    let view = try await coordinator.playerView(for: player)
                    guard generation == token else { return }
                    let observation = try StrategistObservation(playerView: view,
                        playerOrder: state.configuration.playerIDs, rules: state.configuration.rules)
                    guard let decision = strategist.decide(for: observation, legalActions: actions),
                          actions.contains(decision.action) else {
                        errorMessage = "Bot \(player.rawValue) could not choose a legal action."
                        return
                    }
                    action = decision.action
                }
                try await coordinator.send(action, by: player)
                guard generation == token else { return }
                botActions += 1
            }
        } catch {
            guard generation == token else { return }
            errorMessage = "Unable to continue game: \(error)"
        }
    }

    public func resetGame() {
        generation = UUID()
        coordinator = nil
        botSeats = []
        isProcessing = false
        currentState = nil
        currentPlayer = nil
        legalActions = []
        errorMessage = nil
        gamePhase = "Setup"
        standings = nil
    }
}
