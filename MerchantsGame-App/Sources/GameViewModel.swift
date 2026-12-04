import Foundation
import SwiftUI
import MerchantsGame

/// Main view model that manages the game session and publishes state updates to SwiftUI views.
/// Runs on the main thread and coordinates between the game engine and the UI.
@MainActor
public class GameViewModel: ObservableObject {
    private var coordinator: Coordinator?
    private var updateTask: Task<Void, Never>?
    private var lastPlayerCount: Int = 2

    @Published public var currentState: GameState?
    @Published public var currentPlayer: PlayerID?
    @Published public var legalActions: [GameAction] = []
    @Published public var errorMessage: String?
    @Published public var gamePhase: String = "Setup"
    @Published public var standings: Standings?

    public init() {}

    /// Initializes and starts a new game with the specified number of players.
    public func startGame(playerCount: Int) async {
        do {
            self.lastPlayerCount = playerCount
            coordinator = try Coordinator(playerCount: playerCount)
            let initialState = await coordinator!.snapshot()
            self.currentState = initialState

            // Detect phase from initial state using same logic as updates
            if initialState.ending.status == .finished {
                self.gamePhase = "GameOver"
            } else if initialState.turn != nil {
                self.gamePhase = "Play"
            } else if initialState.draft.isComplete {
                self.gamePhase = "Play"
            } else {
                self.gamePhase = "Draft"
            }

            // Set the first player
            if let turn = initialState.turn {
                self.currentPlayer = initialState.configuration.playerIDs[turn.currentSeat]
            } else {
                self.currentPlayer = initialState.configuration.playerIDs.first
            }

            // Subscribe to game updates (this will fetch and emit legal actions)
            subscribeToUpdates()
        } catch {
            self.errorMessage = "Failed to start game: \(error)"
        }
    }

    /// Sends a game action from the current player.
    public func sendAction(_ action: GameAction) async {
        guard let coordinator = coordinator, let player = currentPlayer else {
            self.errorMessage = "Game not ready"
            return
        }

        do {
            try await coordinator.send(action, by: player)
            // Update state after successful action
            let newState = await coordinator.snapshot()
            self.currentState = newState

            // Update current player
            if let turn = newState.turn {
                self.currentPlayer = newState.configuration.playerIDs[turn.currentSeat]
            }

            // Update legal actions
            if let player = currentPlayer {
                await updateLegalActions(for: player)
            }

            // Clear any previous error
            self.errorMessage = nil
        } catch let rejection {
            self.errorMessage = "Action rejected: \(rejection.error.description)"
        }
    }

    /// Updates the legal actions available for the given player.
    private func updateLegalActions(for player: PlayerID) async {
        guard let coordinator = coordinator else { return }

        do {
            let actions = try await coordinator.legalActions(for: player)
            self.legalActions = actions
        } catch {
            // Legal actions update failed - keep existing actions
        }
    }

    /// Subscribes to game updates and publishes state changes.
    private func subscribeToUpdates() {
        guard let coordinator = coordinator else { return }

        // Cancel any existing update task
        updateTask?.cancel()

        updateTask = Task {
            let stream = await coordinator.updates()
            for await update in stream {
                self.currentState = update.newState

                // Update game phase based on game state
                // Phase detection priority:
                // 1. If game finished → "GameOver"
                // 2. If turn exists → "Play" (main game in progress)
                // 3. If draft complete → "Play" (transitioning to main game)
                // 4. Otherwise → "Draft" (cube draft in progress)
                if update.newState.ending.status == .finished {
                    self.gamePhase = "GameOver"
                    // Fetch standings when game ends
                    if let coordinator = self.coordinator {
                        do {
                            self.standings = try await coordinator.standings()
                        } catch {
                            self.errorMessage = "Failed to fetch standings: \(error)"
                        }
                    }
                } else if update.newState.turn != nil {
                    // Turn flow exists → main game in progress
                    self.gamePhase = "Play"
                } else if update.newState.draft.isComplete {
                    // Draft complete but turn not yet started → transition phase
                    self.gamePhase = "Play"
                } else {
                    // Draft in progress (turn is nil, draft not complete)
                    self.gamePhase = "Draft"
                }

                // Update current player and fetch legal actions
                if let turn = update.newState.turn {
                    let newPlayer = update.newState.configuration.playerIDs[turn.currentSeat]
                    if newPlayer != self.currentPlayer {
                        self.currentPlayer = newPlayer
                        await self.updateLegalActions(for: newPlayer)
                    }
                } else if update.newState.turn == nil && !update.newState.draft.isComplete {
                    // During draft - fetch legal actions for current drafter
                    if let player = self.currentPlayer {
                        await self.updateLegalActions(for: player)
                    }
                }

                // Process events (optional - for now just update state)
                for _ in update.events {
                    // Events could be used for animations, sounds, etc.
                }
            }
        }
    }

    /// Deinitializer to clean up the update subscription.
    deinit {
        updateTask?.cancel()
    }

    /// Resets the game state and returns to setup screen.
    public func resetGame() {
        updateTask?.cancel()
        coordinator = nil
        currentState = nil
        currentPlayer = nil
        legalActions = []
        errorMessage = nil
        gamePhase = "Setup"
        standings = nil
    }
}
