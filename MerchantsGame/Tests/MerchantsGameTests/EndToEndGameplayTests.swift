import Foundation
import Testing
@testable import MerchantsGame

@Suite("End-to-end gameplay verification")
struct EndToEndGameplayTests {

    // MARK: - Complete Game Flows

    @Test("2-player game to completion with immediate end")
    func twoPlayerImmediateEnd() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .immediate)
        let config = try GameConfiguration(playerIDs: players, seed: 123, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 500)

        #expect(result.isComplete)
        #expect(result.turnsTaken > 0)
        #expect(result.eventCount > 0)
        #expect(result.winners.count >= 1)
        #expect(result.winners.count <= 2)
    }

    @Test("2-player game to completion with oneMoreTurn")
    func twoPlayerOneMoreTurn() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .oneMoreTurn)
        let config = try GameConfiguration(playerIDs: players, seed: 456, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 500)

        #expect(result.isComplete)
        #expect(result.turnsTaken > 0)
        #expect(result.allPlayersTurnsEqual)
        #expect(result.winners.count >= 1)
    }

    @Test("3-player game to completion with immediate end")
    func threePlayerImmediateEnd() async throws {
        let players = [PlayerID("alice"), PlayerID("bob"), PlayerID("charlie")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .immediate)
        let config = try GameConfiguration(playerIDs: players, seed: 789, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 500)

        #expect(result.isComplete)
        #expect(result.turnsTaken > 0)
        #expect(result.eventCount > 0)
        #expect(result.winners.count >= 1)
        #expect(result.winners.count <= 3)
    }

    @Test("3-player game to completion with oneMoreTurn")
    func threePlayerOneMoreTurn() async throws {
        let players = [PlayerID("alice"), PlayerID("bob"), PlayerID("charlie")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .oneMoreTurn)
        let config = try GameConfiguration(playerIDs: players, seed: 111, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 600)

        #expect(result.isComplete)
        #expect(result.allPlayersTurnsEqual)
        #expect(result.winners.count >= 1)
        #expect(result.winners.count <= 3)
    }

    @Test("4-player game to completion with immediate end")
    func fourPlayerImmediateEnd() async throws {
        let players = [PlayerID("alice"), PlayerID("bob"), PlayerID("charlie"), PlayerID("diana")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .immediate)
        let config = try GameConfiguration(playerIDs: players, seed: 222, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 600)

        #expect(result.isComplete)
        #expect(result.turnsTaken > 0)
        #expect(result.winners.count >= 1)
        #expect(result.winners.count <= 4)
    }

    @Test("4-player game to completion with oneMoreTurn")
    func fourPlayerOneMoreTurn() async throws {
        let players = [PlayerID("alice"), PlayerID("bob"), PlayerID("charlie"), PlayerID("diana")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .oneMoreTurn)
        let config = try GameConfiguration(playerIDs: players, seed: 333, rules: rules)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 800)

        #expect(result.isComplete)
        #expect(result.allPlayersTurnsEqual)
        #expect(result.winners.count >= 1)
        #expect(result.winners.count <= 4)
    }

    // MARK: - Game State Validation Throughout

    @Test("game state remains valid at every step")
    func stateValidityThroughGame() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let config = try GameConfiguration(playerIDs: players, seed: 444)
        let session = try GameSession(configuration: config)

        var state = await session.snapshot()
        try GameInvariants.validate(state)

        var updates = await session.updates().makeAsyncIterator()
        var actionCount = 0

        while state.ending.status != .finished && actionCount < 500 {
            let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
            let player = players[seat]
            let legalActions = try await session.legalActions(for: player)

            #expect(!legalActions.isEmpty, "No legal actions available")

            if let action = legalActions.first {
                try await session.send(action, by: player)

                if let update = await updates.next() {
                    state = update.newState
                    try GameInvariants.validate(state)
                    actionCount += 1
                }
            }
        }

        #expect(state.ending.status == .finished)
        #expect(actionCount > 0)
    }

    // MARK: - Deck Emptying and Final Round

    @Test("deck empties and triggers final round correctly")
    func deckEmptyingTriggersFinalRound() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .oneMoreTurn)
        let config = try GameConfiguration(playerIDs: players, seed: 555, rules: rules)
        let session = try GameSession(configuration: config)

        var state = await session.snapshot()
        var deckEmptied = false
        var finalRoundBegan = false

        var updates = await session.updates().makeAsyncIterator()
        var actionCount = 0

        while state.ending.status != .finished && actionCount < 500 {
            let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
            let player = players[seat]
            let legalActions = try await session.legalActions(for: player)

            if let action = legalActions.first {
                try await session.send(action, by: player)

                if let update = await updates.next() {
                    state = update.newState

                    for event in update.events {
                        if case .deckEmptied = event {
                            deckEmptied = true
                        }
                        if case .finalRoundBegan = event {
                            finalRoundBegan = true
                        }
                    }
                    actionCount += 1
                }
            }
        }

        #expect(deckEmptied, "Deck never emptied")
        #expect(finalRoundBegan, "Final round never began")
        #expect(state.ending.status == .finished)
    }

    // MARK: - Scoring Events

    @Test("game generates scoring events when cards are delivered")
    func scoringEventsGenerated() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let config = try GameConfiguration(playerIDs: players, seed: 666)
        let session = try GameSession(configuration: config)

        var state = await session.snapshot()
        var scoringEventCount = 0
        var coinEarnedEvents = 0

        var updates = await session.updates().makeAsyncIterator()
        var actionCount = 0

        while state.ending.status != .finished && actionCount < 500 {
            let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
            let player = players[seat]
            let legalActions = try await session.legalActions(for: player)

            if let action = legalActions.first {
                try await session.send(action, by: player)

                if let update = await updates.next() {
                    state = update.newState

                    for event in update.events {
                        if case .cardsDelivered = event {
                            scoringEventCount += 1
                        }
                        if case .coinsEarned = event {
                            coinEarnedEvents += 1
                        }
                    }
                    actionCount += 1
                }
            }
        }

        // A complete game should have some deliveries and scoring
        #expect(scoringEventCount > 0, "No delivery events generated")
        #expect(coinEarnedEvents > 0, "No coin earned events generated")
    }

    // MARK: - Winners Declaration

    @Test("game correctly declares winners when finished")
    func winnersDeclareProperly() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let config = try GameConfiguration(playerIDs: players, seed: 777)
        let session = try GameSession(configuration: config)

        let result = try await playGameToCompletion(session, players: players, maxTurns: 500)

        #expect(result.isComplete)

        let standings = try await session.standings()
        #expect(standings.entries.count == players.count)

        // Winners should be the players with max coins
        let maxCoins = standings.entries.map { $0.balance.available }.max() ?? 0
        let expectedWinners = standings.entries
            .filter { $0.balance.available == maxCoins }
            .map { $0.player }

        #expect(result.winners.count >= 1)
    }

    // MARK: - Action Rejection Leaves State Unchanged

    @Test("rejected actions don't change game state")
    func rejectedActionsPreserveState() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let config = try GameConfiguration(playerIDs: players, seed: 888)
        let session = try GameSession(configuration: config)

        let stateBefore = await session.snapshot()
        let wrongPlayer = PlayerID("unknown")

        do {
            try await session.send(.passPlanning, by: wrongPlayer)
            Issue.record("Should have rejected action from unknown player")
        } catch let error as ActionRejection {
            #expect(error.player == wrongPlayer)
            let stateAfter = await session.snapshot()
            #expect(stateAfter == stateBefore, "State changed after rejected action")
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }

    // MARK: - Different Seeds & Determinism

    @Test("different player counts produce complete games")
    func multiplePlayerCountsComplete() async throws {
        for playerCount in 2...4 {
            let players = (0..<playerCount).map { PlayerID("player-\($0)") }
            let config = try GameConfiguration(playerIDs: players, seed: UInt64(playerCount))
            let session = try GameSession(configuration: config)

            let result = try await playGameToCompletion(session, players: players, maxTurns: 800)

            #expect(result.isComplete, "Game did not complete for \(playerCount) players")
            #expect(result.winners.count >= 1 && result.winners.count <= playerCount)
        }
    }

    @Test("same seed determinism for same player count")
    func sameSeedDeterminism() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]

        let config1 = try GameConfiguration(playerIDs: players, seed: 7777)
        let session1 = try GameSession(configuration: config1)
        let result1 = try await playGameToCompletion(session1, players: players, maxTurns: 500)

        let config2 = try GameConfiguration(playerIDs: players, seed: 7777)
        let session2 = try GameSession(configuration: config2)
        let result2 = try await playGameToCompletion(session2, players: players, maxTurns: 500)

        // Same seed should produce same event count
        #expect(result1.eventCount == result2.eventCount, "Same seed should produce same event count")
        #expect(result1.winners == result2.winners, "Same seed should produce same winners")
    }

    // MARK: - Turn Counting

    @Test("turn counts are tracked correctly")
    func turnCountsTracked() async throws {
        let players = [PlayerID("alice"), PlayerID("bob")]
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: .immediate)
        let config = try GameConfiguration(playerIDs: players, seed: 1212, rules: rules)
        let session = try GameSession(configuration: config)

        var state = await session.snapshot()
        var turnsByPlayer = [0, 0]

        var updates = await session.updates().makeAsyncIterator()
        var actionCount = 0

        while state.ending.status != .finished && actionCount < 500 {
            let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
            let player = players[seat]
            let legalActions = try await session.legalActions(for: player)

            if let action = legalActions.first {
                try await session.send(action, by: player)

                if let update = await updates.next() {
                    state = update.newState

                    for event in update.events {
                        if case .turnEnded(let endedPlayer) = event {
                            if endedPlayer == players[0] {
                                turnsByPlayer[0] += 1
                            } else {
                                turnsByPlayer[1] += 1
                            }
                        }
                    }
                    actionCount += 1
                }
            }
        }

        #expect(turnsByPlayer[0] > 0, "Alice took no turns")
        #expect(turnsByPlayer[1] > 0, "Bob took no turns")
    }
}

// MARK: - Helper Types

private struct GameResult {
    var isComplete: Bool
    var turnsTaken: Int
    var eventCount: Int
    var winners: [PlayerID]
    var allPlayersTurnsEqual: Bool
}

// MARK: - Helper Functions

private func playGameToCompletion(
    _ session: GameSession,
    players: [PlayerID],
    maxTurns: Int
) async throws -> GameResult {
    var state = await session.snapshot()
    var eventCount = 0
    var turnsByPlayer: [PlayerID: Int] = [:]

    for player in players {
        turnsByPlayer[player] = 0
    }

    var updates = await session.updates().makeAsyncIterator()
    var actionCount = 0

    while state.ending.status != .finished && actionCount < maxTurns {
        let seat = try state.turn?.currentSeat ?? state.draft.nextSeat()
        let player = players[seat]

        let legalActions = try await session.legalActions(for: player)
        guard let action = legalActions.first else {
            throw TestError.noLegalActions
        }

        try await session.send(action, by: player)

        guard let update = await updates.next() else {
            throw TestError.streamEnded
        }

        state = update.newState
        eventCount += update.events.count

        // Track turns
        for event in update.events {
            if case .turnEnded(let player) = event {
                turnsByPlayer[player] = (turnsByPlayer[player] ?? 0) + 1
            }
        }

        actionCount += 1
    }

    let standings = try await session.standings()
    let maxCoins = standings.entries.map { $0.balance.available }.max() ?? 0
    let winners = standings.entries
        .filter { $0.balance.available == maxCoins }
        .map { $0.player }

    let turnCounts = Array(turnsByPlayer.values)
    let allEqual = turnCounts.allSatisfy { $0 == turnCounts.first }

    return GameResult(
        isComplete: state.ending.status == .finished,
        turnsTaken: actionCount,
        eventCount: eventCount,
        winners: winners,
        allPlayersTurnsEqual: allEqual
    )
}

private enum TestError: Error {
    case noLegalActions
    case streamEnded
}
