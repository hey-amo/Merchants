import MerchantsGame
import XCTest

final class GamePackageIntegrationTests: XCTestCase {
    func testProjectCanStartAndAdvanceGameSession() async throws {
        let players = [PlayerID("Player 1"), PlayerID("Player 2")]
        let configuration = try GameConfiguration(
            playerIDs: players,
            seed: 42,
            firstPlayer: .fixed(players[0])
        )
        let session = try GameSession(configuration: configuration)
        let initial = await session.snapshot()
        let seat = try initial.draft.nextSeat()
        let player = players[seat]
        let actions = try await session.legalActions(for: player)
        let action = try XCTUnwrap(actions.first)

        try await session.send(action, by: player)

        let updated = await session.snapshot()
        XCTAssertEqual(updated.draft.picksMade, 1)
    }
}
