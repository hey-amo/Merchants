import Foundation
import MerchantsGame

/// Pure Swift wrapper around GameSession for SwiftUI integration.
/// Owns the GameSession and provides async interfaces for game operations.
public final class Coordinator: Sendable {
    private let session: GameSession

    /// Initializes a coordinator with a new game session for the given player count.
    public init(playerCount: Int) throws {
        let playerIDs = (0..<playerCount).map { PlayerID("Player\($0 + 1)") }
        let configuration = try GameConfiguration.randomSeeded(playerIDs: playerIDs)
        self.session = try GameSession(configuration: configuration)
    }

    init(configuration: GameConfiguration) throws {
        self.session = try GameSession(configuration: configuration)
    }

    /// Sends a game action from a player to the session.
    public func send(_ action: GameAction, by player: PlayerID) async throws(ActionRejection) {
        try await session.send(action, by: player)
    }

    /// Returns a snapshot of the current game state.
    public func snapshot() async -> GameState {
        await session.snapshot()
    }

    /// Returns the legal actions available for a player.
    public func legalActions(for player: PlayerID) async throws(EngineError) -> [GameAction] {
        try await session.legalActions(for: player)
    }

    public func playerView(for player: PlayerID) async throws -> PlayerView {
        try await session.playerView(for: player)
    }

    /// Returns the current standings/scores.
    public func standings() async throws -> Standings {
        try await session.standings()
    }

    /// Returns an async stream of game updates (state changes and events).
    public func updates() async -> AsyncStream<GameUpdate> {
        await session.updates()
    }
}
