import XCTest

final class SetupNavigationTests: XCTestCase {
    func testSetupDefaultsToOneHumanAndThreeBots() {
        let app = XCUIApplication()
        app.launch()

        let newGame = app.buttons["New game"]
        XCTAssertTrue(newGame.waitForExistence(timeout: 10))
        newGame.tap()
        XCTAssertTrue(app.staticTexts["Start new game"].waitForExistence(timeout: 5))

        XCTAssertEqual(app.buttons["setup.kind.Player 1"].label, "Human")
        for player in 2...4 {
            XCTAssertEqual(app.buttons["setup.kind.Player \(player)"].label, "Bot")
        }
    }

    func testMainMenuToDraftBoardAndBack() {
        let app = XCUIApplication()
        app.launch()

        setUpTwoPlayers(in: app)
        let secondPlayerKind = app.buttons["setup.kind.Player 2"]
        secondPlayerKind.tap()
        XCTAssertEqual(secondPlayerKind.label, "Human")

        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Cube Snake Draft"].waitForExistence(timeout: 10))

        let draft = pickDraftActions(4, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["game.board"].waitForExistence(timeout: 10))
        completeHumanTurn(in: app, draft: draft)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Start new game"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["setup.kind.Player 2"].label, "Human")
        XCTAssertFalse(app.buttons["Remove Player 3"].exists)
    }

    func testBotSeatDraftsAutomatically() {
        let app = XCUIApplication()
        app.launch()

        setUpTwoPlayers(in: app)
        XCTAssertEqual(app.buttons["setup.kind.Player 2"].label, "Bot")
        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Cube Snake Draft"].waitForExistence(timeout: 10))

        pickDraftActions(2, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["game.board"].waitForExistence(timeout: 10))
    }

    private func setUpTwoPlayers(in app: XCUIApplication) {
        let newGame = app.buttons["New game"]
        XCTAssertTrue(newGame.waitForExistence(timeout: 10))
        newGame.tap()

        XCTAssertTrue(app.staticTexts["Start new game"].waitForExistence(timeout: 5))
        app.buttons["Remove Player 4"].tap()
        app.buttons["Remove Player 3"].tap()
    }

    @discardableResult
    private func pickDraftActions(_ count: Int, in app: XCUIApplication) -> [String: [String: Int]] {
        var draft: [String: [String: Int]] = [:]
        let draftActions = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "draft.action.")
        )
        for _ in 0..<count {
            let action = draftActions.firstMatch
            let ready = NSPredicate(format: "exists == true AND hittable == true AND enabled == true")
            guard XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: ready, object: action)], timeout: 10) == .completed else {
                XCTFail("No draft action became available")
                return draft
            }
            let progress = app.descendants(matching: .any)["draft.progress"]
            guard let value = progress.value as? String, let picks = Int(value) else {
                XCTFail("Draft progress is unavailable")
                return draft
            }
            let player = app.descendants(matching: .any)["game.current-player"].label
                .components(separatedBy: ": ").last ?? ""
            let words = action.label.components(separatedBy: " ")
            guard !player.isEmpty, words.count >= 2 else {
                XCTFail("Draft player or cube is unavailable")
                return draft
            }
            let good = words[1]
            action.tap()
            let advanced = NSPredicate { _, _ in
                if app.descendants(matching: .any)["game.board"].exists { return true }
                guard progress.exists, let value = progress.value as? String, let current = Int(value) else {
                    return false
                }
                return current > picks
            }
            guard XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: advanced, object: nil)], timeout: 10) == .completed else {
                XCTFail("Draft did not advance after selecting a cube")
                return draft
            }
            draft[player, default: [:]][good, default: 0] += 1
        }
        return draft
    }

    private func completeHumanTurn(in app: XCUIApplication, draft: [String: [String: Int]]) {
        let player = app.descendants(matching: .any)["game.current-player"]
        XCTAssertTrue(player.waitForExistence(timeout: 10))
        let previousPlayer = player.label
        let previousName = previousPlayer.components(separatedBy: ": ").last
        let players = ["Player1", "Player2"]
        let balances = players.map { app.descendants(matching: .any)["game.coins.\($0)"] }
        for (index, balance) in balances.enumerated() {
            XCTAssertTrue(balance.waitForExistence(timeout: 5))
            XCTAssertEqual(balance.label, players[index] + (players[index] == previousName ? ", current player" : ""))
            XCTAssertEqual(balance.value as? String, "0 coins")
        }

        let slots = (1...6).map { app.descendants(matching: .any)["market.slot.\($0)"] }
        let initialMarket = slots.map { $0.label }
        for (index, label) in initialMarket.enumerated() {
            XCTAssertTrue(label.hasPrefix("Slot \(index + 1): "), "Unexpected market slot: \(label)")
            XCTAssertFalse(label.hasSuffix(": Empty"))
        }

        let boardScroll = app.scrollViews.firstMatch
        XCTAssertTrue(boardScroll.waitForExistence(timeout: 5))
        app.buttons["Show actions"].tap()
        let pass = app.buttons["Pass Planning"]
        guard pass.waitForExistence(timeout: 10) else {
            XCTFail("Pass Planning is not present after opening actions")
            return
        }
        guard scrollToHittable(pass, in: boardScroll) else {
            XCTFail("Pass Planning is unavailable")
            return
        }
        pass.tap()
        XCTAssertTrue(app.buttons["Draw 2"].waitForExistence(timeout: 10))

        let deliveries = app.buttons.matching(NSPredicate(
            format: "label MATCHES %@", "Deliver (Sugar|Indigo|Spices|Tea|Silk|Lumber) to slot [1-6]"
        ))
        var choice: (XCUIElement, String, Int)?
        for _ in 0..<8 {
            for button in deliveries.allElementsBoundByIndex where button.isHittable && button.isEnabled {
                let parts = button.label.components(separatedBy: " ")
                guard parts.count == 5, let slot = Int(parts[4]), (1...6).contains(slot) else { continue }
                let good = parts[1]
                if initialMarket[slot - 1] != "Slot \(slot): \(good)" ||
                    initialMarket.enumerated().allSatisfy({ $0.element == "Slot \($0.offset + 1): \(good)" }) {
                    choice = (button, good, slot)
                    break
                }
            }
            if choice != nil { break }
            boardScroll.swipeUp()
        }
        guard let (delivery, good, slot) = choice else {
            XCTFail("No visible delivery that changes a marketplace slot")
            return
        }
        delivery.tap()

        let changedPlayer = NSPredicate { _, _ in player.exists && player.label != previousPlayer }
        guard XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: changedPlayer, object: nil)], timeout: 10) == .completed else {
            XCTFail("The active player did not change after delivery")
            return
        }

        for _ in 0..<8 where !slots[0].isHittable { boardScroll.swipeDown() }
        var finalMarket: [String] = []
        for (index, marketSlot) in slots.enumerated() {
            let expected = index == slot - 1 ? "Slot \(slot): \(good)" : initialMarket[index]
            XCTAssertEqual(marketSlot.label, expected)
            finalMarket.append(expected)
        }
        let demand = finalMarket.filter { $0.hasSuffix(": \(good)") }.count
        let currentName = player.label.components(separatedBy: ": ").last
        for (index, balance) in balances.enumerated() {
            let cubes = draft[players[index]]?[good] ?? 0
            XCTAssertEqual(balance.label, players[index] + (players[index] == currentName ? ", current player" : ""))
            XCTAssertEqual(balance.value as? String, "\(cubes * demand) coins")
        }
    }

    private func scrollToHittable(_ element: XCUIElement, in scrollView: XCUIElement) -> Bool {
        for _ in 0..<8 {
            if element.exists && element.isHittable && element.isEnabled { return true }
            scrollView.swipeUp()
        }
        return element.exists && element.isHittable && element.isEnabled
    }
}
