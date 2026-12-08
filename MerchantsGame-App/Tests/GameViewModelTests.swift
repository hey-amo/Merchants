import Testing
import MerchantsGame
@testable import MerchantsGame_App

@MainActor
struct GameViewModelTests {
    private func configuration(first: Int) throws -> GameConfiguration {
        let players = [PlayerID("Player1"), PlayerID("Player2")]
        return try GameConfiguration(playerIDs: players, seed: 42, firstPlayer: .fixed(players[first]))
    }

    @Test func snakeDraftUsesNextSeatAndLegalShipsThenStartsTurns() async throws {
        let model = GameViewModel()
        try await model.startGame(configuration: configuration(first: 0))
        for (pick, expectedSeat) in [1, 0, 0, 1].enumerated() {
            let state = try #require(model.currentState)
            #expect(state.draft.picksMade == pick)
            #expect(model.currentSeat == expectedSeat)
            let nextSeat = try state.draft.nextSeat()
            #expect(model.currentPlayer == state.configuration.playerIDs[nextSeat])
            let action = try #require(model.legalActions.first)
            if pick >= 2 {
                let otherShip = state.fleets[expectedSeat].ships.firstIndex { $0.cargo.isEmpty }
                if case .draftCube(_, let ship) = action { #expect(ship == otherShip) }
                else { Issue.record("Expected draft action") }
            }
            await model.sendAction(action)
            #expect(model.errorMessage == nil)
        }
        #expect(model.gamePhase == "Play")
        #expect(model.currentState?.draft.isComplete == true)
        #expect(model.currentSeat == model.currentState?.turn?.currentSeat)
        #expect(!model.legalActions.isEmpty)
    }

    @Test func botDraftsAndPlaysUntilHumanCanAct() async throws {
        let model = GameViewModel()
        try await model.startGame(configuration: configuration(first: 1), botSeats: [0])
        #expect(model.currentState?.draft.picksMade == 1)
        #expect(model.currentSeat == 1)
        #expect(!model.isBotTurn)
        for _ in 0..<2 {
            let action = try #require(model.legalActions.first)
            await model.sendAction(action)
        }
        #expect(model.currentState?.draft.isComplete == true)
        #expect(model.gamePhase == "Play")
        #expect(model.currentSeat == 1)
        #expect(!model.legalActions.isEmpty)
        #expect(model.errorMessage == nil)
        let pass = try #require(model.legalActions.first { $0 == .passPlanning })
        await model.sendAction(pass)
        let trade = try #require(model.legalActions.first { $0 == .drawCards || $0 == .skipTrading })
        await model.sendAction(trade)
        #expect(model.currentSeat == 1)
        #expect(!model.isBotTurn)
        #expect(!model.legalActions.isEmpty)
        #expect(model.errorMessage == nil)
    }

    @Test func invalidInputAndStaleActionsAreReported() async throws {
        let model = GameViewModel()
        await model.startGame(playerCount: -1)
        #expect(model.errorMessage != nil)
        #expect(model.currentState == nil)
        await model.startGame(playerCount: 2, botSeats: [2])
        #expect(model.errorMessage != nil)
        try await model.startGame(configuration: configuration(first: 0))
        await model.sendAction(.passPlanning)
        #expect(model.errorMessage != nil)
        #expect(model.currentState?.draft.picksMade == 0)
        #expect(!model.legalActions.isEmpty)
    }

    @Test(arguments: [3, 4])
    func largerDraftsFollowEngineSeatOrder(playerCount: Int) async throws {
        let players = (1...playerCount).map { PlayerID("Player\($0)") }
        let configuration = try GameConfiguration(
            playerIDs: players, seed: 42, firstPlayer: .fixed(players[1])
        )
        let model = GameViewModel()
        try await model.startGame(configuration: configuration)
        for _ in 0..<(playerCount * 2) {
            let state = try #require(model.currentState)
            let seat = try state.draft.nextSeat()
            #expect(model.currentSeat == seat)
            await model.sendAction(try #require(model.legalActions.first))
            #expect(model.errorMessage == nil)
        }
        #expect(model.gamePhase == "Play")
        #expect(model.currentState?.turn?.currentSeat == 1)
    }

    struct FullGameCase: Sendable {
        let players: Int
        let bots: Set<Int>
        let seed: UInt64
        let endRule: EndGameRule
        var strategicHuman = false
    }

    @Test(arguments: [
        FullGameCase(players: 2, bots: [], seed: 11, endRule: .oneMoreTurn),
        FullGameCase(players: 2, bots: [0], seed: 12, endRule: .immediate),
        FullGameCase(players: 2, bots: [1], seed: 14, endRule: .oneMoreTurn, strategicHuman: true),
        FullGameCase(players: 2, bots: [0, 1], seed: 13, endRule: .oneMoreTurn),
        FullGameCase(players: 3, bots: [], seed: 21, endRule: .immediate),
        FullGameCase(players: 3, bots: [1], seed: 22, endRule: .oneMoreTurn),
        FullGameCase(players: 3, bots: [0, 2], seed: 23, endRule: .oneMoreTurn),
        FullGameCase(players: 3, bots: [0, 1, 2], seed: 24, endRule: .immediate),
        FullGameCase(players: 4, bots: [], seed: 31, endRule: .oneMoreTurn),
        FullGameCase(players: 4, bots: [1, 3], seed: 32, endRule: .immediate, strategicHuman: true),
        FullGameCase(players: 4, bots: [0, 1, 3], seed: 33, endRule: .oneMoreTurn),
        FullGameCase(players: 4, bots: [0, 1, 2, 3], seed: 34, endRule: .oneMoreTurn)
    ])
    func completeGameAndReplay(game: FullGameCase) async throws {
        let players = (1...game.players).map { PlayerID("Player\($0)") }
        let rules = try GameRules(specialCardCatalog: .standard, endGameRule: game.endRule)
        let configuration = try GameConfiguration(
            playerIDs: players, seed: game.seed, firstPlayer: .fixed(players[0]), rules: rules
        )
        let model = GameViewModel()
        try await model.startGame(configuration: configuration, botSeats: game.bots)

        var humanActions = 0
        var deliveries = 0
        var draws = 0
        var purchases = 0
        var exchanges = 0
        let strategist = AIStrategist(personality: .aggressive, logger: { _ in })
        for _ in 0..<1000 {
            try #require(model.errorMessage == nil, "Game error: \(model.errorMessage ?? "")")
            #expect(!model.isProcessing)
            if model.gamePhase == "GameOver" { break }
            let state = try #require(model.currentState)
            let player = try #require(model.currentPlayer)
            #expect(!model.isBotTurn)
            let actions = model.legalActions
            let action: GameAction
            if state.turn == nil {
                action = try #require(actions.first)
            } else if game.strategicHuman {
                let view = try state.playerView(for: player)
                let observation = try StrategistObservation(playerView: view, playerOrder: players, rules: rules)
                action = try #require(strategist.chooseAction(for: observation, legalActions: actions))
            } else if actions.contains(.passPlanning) {
                action = .passPlanning
            } else if actions.contains(.endPlanning) {
                action = .endPlanning
            } else {
                let seat = try #require(model.currentSeat)
                if state.hands[seat].count <= 4 && actions.contains(.drawCards) {
                    action = .drawCards
                } else if let delivery = actions.first(where: {
                    if case .deliverCards = $0 { return true }
                    return false
                }) {
                    action = delivery
                } else {
                    action = try #require(actions.first)
                }
            }
            #expect(actions.contains(action), "Only legal human actions may be sent")
            #expect(state.configuration.playerIDs.contains(player))
            switch action {
            case .drawCards: draws += 1
            case .deliverCards: deliveries += 1
            case .buySpecialCard: purchases += 1
            case .exchangeCube: exchanges += 1
            default: break
            }
            humanActions += 1
            await model.sendAction(action)
        }

        let state = try #require(model.currentState)
        #expect(model.gamePhase == "GameOver", "Game did not finish within the action limit")
        #expect(state.ending.status == .finished)
        #expect(state.deck.remaining == 0)
        #expect(model.currentPlayer == nil)
        #expect(model.legalActions.isEmpty)
        #expect(model.errorMessage == nil)
        let standings = try #require(model.standings)
        let expectedStandings = try state.ending.standings(players: players, bank: state.bank)
        #expect(standings == expectedStandings)
        #expect(standings.entries.count == game.players)
        #expect(!standings.winners.isEmpty)
        let highestBalance = try #require(standings.entries.map(\.balance.available).max())
        #expect(Set(standings.winners) == Set(standings.entries.filter {
            $0.balance.available == highestBalance
        }.map(\.player)))
        if game.bots.count < game.players {
            #expect(humanActions > 0)
            #expect(draws > 0)
            #expect(deliveries > 0)
            if game.strategicHuman {
                #expect(purchases + exchanges > 0)
            }
        }

        model.resetGame()
        #expect(model.currentState == nil)
        #expect(model.standings == nil)
        #expect(model.gamePhase == "Setup")
        await model.startGame(playerCount: game.players, botSeats: [0])
        #expect(model.gamePhase == "Draft")
        #expect((model.currentState?.draft.picksMade ?? 2) <= 1)
        #expect(model.standings == nil)
        #expect(model.botSeats == [0])
        #expect(!model.isBotTurn)
        #expect(model.errorMessage == nil)
        #expect(!model.legalActions.isEmpty)
    }

    @Test func publicReplayCanCompleteASecondGame() async throws {
        let model = GameViewModel()
        for _ in 0..<2 {
            await model.startGame(playerCount: 2)
            for _ in 0..<1000 {
                try #require(model.errorMessage == nil, "Game error: \(model.errorMessage ?? "")")
                if model.gamePhase == "GameOver" { break }
                let state = try #require(model.currentState)
                let actions = model.legalActions
                let action: GameAction
                if state.turn == nil {
                    action = try #require(actions.first)
                } else if actions.contains(.passPlanning) {
                    action = .passPlanning
                } else if actions.contains(.drawCards),
                          state.hands[try #require(model.currentSeat)].count <= 4 {
                    action = .drawCards
                } else if let delivery = actions.first(where: {
                    if case .deliverCards = $0 { return true }
                    return false
                }) {
                    action = delivery
                } else {
                    action = try #require(actions.first)
                }
                await model.sendAction(action)
            }
            #expect(model.gamePhase == "GameOver")
            #expect(model.currentState?.ending.status == .finished)
            #expect(model.standings != nil)
            model.resetGame()
            #expect(model.gamePhase == "Setup")
            #expect(model.standings == nil)
        }
    }
}
