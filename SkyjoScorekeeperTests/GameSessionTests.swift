import XCTest
@testable import SkyjoScorekeeper

final class GameSessionTests: XCTestCase {

    // MARK: - Helpers

    private func makeSession(names: [String] = ["Alice", "Bob", "Carol"]) -> GameSession {
        GameSession(players: names.map { Player(name: $0) })
    }

    private func commit(_ session: GameSession, scores: [Int], skyjoIndex: Int? = nil) {
        let entries = Dictionary(uniqueKeysWithValues: zip(session.players.map(\.id), scores))
        let skyjoID = skyjoIndex.map { session.players[$0].id }
        session.commitRound(entries: entries, skyjoPlayerID: skyjoID)
    }

    // MARK: - Round number

    func testInitialRoundNumberIsOne() {
        let session = makeSession()
        XCTAssertEqual(session.currentRoundNumber, 1)
    }

    func testRoundNumberIncrementsAfterCommit() {
        let session = makeSession()
        commit(session, scores: [5, 8, 3])
        XCTAssertEqual(session.currentRoundNumber, 2)
        commit(session, scores: [2, 4, 1])
        XCTAssertEqual(session.currentRoundNumber, 3)
    }

    // MARK: - Totals

    func testTotalsAccumulateAcrossRounds() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 10])
        commit(session, scores: [3, 7])
        let standings = session.standings
        let alice = standings.first { $0.player.name == "Alice" }!
        let bob = standings.first { $0.player.name == "Bob" }!
        XCTAssertEqual(alice.total, 8)
        XCTAssertEqual(bob.total, 17)
    }

    func testNegativeScoresApply() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [-5, 10])
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, -5)
    }

    // MARK: - Doubling rule

    func testSkyjoPlayerDoubledWhenNotLowest() {
        // Alice calls Skyjo with 8, Bob has 5 (lower). Alice's score should double to 16.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [8, 5], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 16)
    }

    func testSkyjoPlayerNotDoubledWhenIsLowest() {
        // Alice calls Skyjo with 3, Bob has 8 (higher). Alice has minimum — no doubling.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [3, 8], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 3)
    }

    func testSkyjoPlayerDoubledWhenTiedForLowest() {
        // Alice and Bob both score 5. Alice calls Skyjo — tied, not strictly lowest, so doubled.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 5], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 10)
    }

    func testNoDoublingWhenSkyjoPlayerIsNil() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [8, 5], skyjoIndex: nil)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 8)
    }

    func testDoublingOnlyAffectsSkyjoPlayer() {
        // Only Alice is doubled; Bob's score is unchanged.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [8, 5], skyjoIndex: 0)
        let bob = session.standings.first { $0.player.name == "Bob" }!
        XCTAssertEqual(bob.total, 5)
    }

    func testSkyjoPlayerNotDoubledWhenScoreIsNegative() {
        // Alice ends the round with -3 (not lowest — Bob has -5). Negative score, no doubling.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [-3, -5], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, -3)
    }

    func testSkyjoPlayerNotDoubledWhenScoreIsZero() {
        // Alice ends the round with 0 (Bob has -2, so Alice is not lowest). Zero is not positive.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [0, -2], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 0)
    }

    // MARK: - Standings order

    func testStandingsSortedAscending() {
        let session = makeSession(names: ["Alice", "Bob", "Carol"])
        commit(session, scores: [15, 5, 10])
        let totals = session.standings.map(\.total)
        XCTAssertEqual(totals, totals.sorted())
    }

    func testLeaderIsPlayerWithLowestTotal() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [10, 5])
        let bob = session.standings.first { $0.player.name == "Bob" }!
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertTrue(bob.isLeader)
        XCTAssertFalse(alice.isLeader)
    }

    func testAllPlayersMarkedLeaderWhenTied() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [7, 7])
        XCTAssertTrue(session.standings.allSatisfy(\.isLeader))
    }

    func testNoRoundsEveryoneIsLeader() {
        let session = makeSession(names: ["Alice", "Bob"])
        // All totals are 0 — minimum is 0, so everyone is a leader
        XCTAssertTrue(session.standings.allSatisfy(\.isLeader))
    }

    // MARK: - isGameOver

    func testGameNotOverBelowThreshold() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [40, 50])
        XCTAssertFalse(session.isGameOver)
    }

    func testGameOverAtExactlyOneHundred() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [60, 30])
        commit(session, scores: [40, 10])
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 100)
        XCTAssertTrue(session.isGameOver)
    }

    func testGameOverAboveOneHundred() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [110, 20])
        XCTAssertTrue(session.isGameOver)
    }

    func testGameOverWhenAnyPlayerCrossesThreshold() {
        // Bob crosses 100; Alice is still low. Game is still over.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 110])
        XCTAssertTrue(session.isGameOver)
    }

    // MARK: - Winners

    func testSingleWinner() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 110])
        XCTAssertEqual(session.winners.count, 1)
        XCTAssertEqual(session.winners[0].name, "Alice")
    }

    func testTiebreakerByFinalRoundScore() {
        // Alice and Bob tied at 20 total. Last round: Alice 8, Bob 12. Alice wins tiebreaker.
        let session = makeSession(names: ["Alice", "Bob", "Carol"])
        commit(session, scores: [12, 8, 5])
        commit(session, scores: [8, 12, 95])
        // Carol crosses 100. Alice and Bob tied at 20.
        XCTAssertTrue(session.isGameOver)
        let winners = session.winners
        XCTAssertEqual(winners.count, 1)
        XCTAssertEqual(winners[0].name, "Alice", "Alice had lower last-round score (8 vs 12)")
        XCTAssertEqual(session.outcome.standings.map(\.player.id), session.standings.map(\.player.id))
    }

    func testTiedWinnersWhenLastRoundAlsoTied() {
        let session = makeSession(names: ["Alice", "Bob", "Carol"])
        commit(session, scores: [10, 10, 5])
        commit(session, scores: [10, 10, 95])
        // Carol crosses 100. Alice and Bob tied at 20, same last-round score (10).
        XCTAssertTrue(session.isGameOver)
        let winners = session.winners
        XCTAssertEqual(winners.count, 2)
        XCTAssertTrue(winners.contains { $0.name == "Alice" })
        XCTAssertTrue(winners.contains { $0.name == "Bob" })
    }

    func testWinnersEmptyWhenGameNotOver() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 10])
        XCTAssertTrue(session.winners.isEmpty)
    }

    // MARK: - Undo

    func testUndoRemovesLastRound() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [10, 20])
        commit(session, scores: [5, 15])
        session.undoLastRound()
        XCTAssertEqual(session.rounds.count, 1)
        XCTAssertEqual(session.currentRoundNumber, 2)
    }

    func testUndoRestoresTotals() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [10, 20])
        commit(session, scores: [5, 15])
        session.undoLastRound()
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.total, 10)
    }

    func testUndoOnEmptyRoundsIsNoOp() {
        let session = makeSession(names: ["Alice", "Bob"])
        session.undoLastRound()
        XCTAssertEqual(session.rounds.count, 0)
    }

    func testUndoCanReverseGameOver() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 110])
        XCTAssertTrue(session.isGameOver)
        session.undoLastRound()
        XCTAssertFalse(session.isGameOver)
    }

    func testCommitRoundIgnoredAfterGameOver() {
        // A second window's entry sheet must not add rounds to a finished game.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 110])
        XCTAssertTrue(session.isGameOver)
        commit(session, scores: [3, 4])
        XCTAssertEqual(session.rounds.count, 1)
    }

    // MARK: - lastRoundScore

    func testLastRoundScoreReflectsMostRecentAppliedScore() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 20])
        commit(session, scores: [8, 5], skyjoIndex: 0)
        // Alice called Skyjo with 8, Bob has 5 — Alice gets doubled to 16
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.lastRoundScore, 16)
    }

    func testLastRoundScoreIsNilBeforeFirstRound() {
        let session = makeSession(names: ["Alice", "Bob"])
        XCTAssertNil(session.standings.first?.lastRoundScore)
    }

    // MARK: - Shared doubling rule (isDoubled)

    func testIsDoubledWhenAboveOther() {
        XCTAssertTrue(GameSession.isDoubled(raw: 8, minOther: 5))
    }

    func testIsDoubledWhenTiedWithOther() {
        XCTAssertTrue(GameSession.isDoubled(raw: 5, minOther: 5))
    }

    func testIsNotDoubledWhenStrictlyLowest() {
        XCTAssertFalse(GameSession.isDoubled(raw: 3, minOther: 8))
    }

    func testIsNotDoubledWhenNegative() {
        XCTAssertFalse(GameSession.isDoubled(raw: -3, minOther: -5))
    }

    func testIsNotDoubledWhenZero() {
        XCTAssertFalse(GameSession.isDoubled(raw: 0, minOther: -2))
    }

    func testIsDoubledAgreesWithCommitRound() {
        // The shared function and the engine's applied score must not drift.
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [8, 5], skyjoIndex: 0)
        let alice = session.standings.first { $0.player.name == "Alice" }!
        XCTAssertEqual(alice.lastRoundScore, GameSession.isDoubled(raw: 8, minOther: 5) ? 16 : 8)
    }

    // MARK: - wasTieBroken

    func testWasTieBrokenTrueWhenTiebreakerDecides() {
        let session = makeSession(names: ["Alice", "Bob", "Carol"])
        commit(session, scores: [12, 8, 5])
        commit(session, scores: [8, 12, 95])
        // Alice and Bob tie at 20; Alice wins by the lower final round (8 vs 12).
        XCTAssertTrue(session.wasTieBroken)
    }

    func testWasTieBrokenFalseWhenCoWinners() {
        let session = makeSession(names: ["Alice", "Bob", "Carol"])
        commit(session, scores: [10, 10, 5])
        commit(session, scores: [10, 10, 95])
        // Alice and Bob tie completely — co-winners, nothing to break.
        XCTAssertFalse(session.wasTieBroken)
    }

    func testWasTieBrokenFalseWhenSingleOutrightWinner() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 110])
        XCTAssertFalse(session.wasTieBroken)
    }

    func testWasTieBrokenFalseWhenGameNotOver() {
        let session = makeSession(names: ["Alice", "Bob"])
        commit(session, scores: [5, 10])
        XCTAssertFalse(session.wasTieBroken)
    }

    // MARK: - Score status thresholds

    func testScoreStatusNormalBelowDanger() {
        XCTAssertEqual(GameSession.scoreStatus(for: 84), .normal)
    }

    func testScoreStatusApproachingAtDangerThreshold() {
        XCTAssertEqual(GameSession.scoreStatus(for: 85), .approaching)
        XCTAssertEqual(GameSession.scoreStatus(for: 99), .approaching)
    }

    func testScoreStatusBustAtThreshold() {
        XCTAssertEqual(GameSession.scoreStatus(for: 100), .bust)
        XCTAssertEqual(GameSession.scoreStatus(for: 130), .bust)
    }
}

// MARK: - Adaptive layout

final class AdaptiveLayoutTests: XCTestCase {

    func testLayoutModeFollowsAvailableSpace() {
        XCTAssertEqual(LayoutMode(size: CGSize(width: 402, height: 778)), .tall, "iPhone, portrait")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 393, height: 460)), .short, "iPhone Mirroring, pulled short")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 951, height: 629)), .wide, "iPhone Duo, open")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 382, height: 644)), .tall, "iPhone Duo, closed (outer display)")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 669, height: 911)), .tall, "iPhone Duo, propped (tabletop)")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 1180, height: 796)), .wide, "iPad, landscape")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 820, height: 1136)), .tall, "iPad, portrait")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 720, height: 580)), .wide, "fitted entry panel, 8 players")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 540, height: 620)), .tall, "iOS 17 form sheet")
    }

    func testLayoutModeBoundaries() {
        XCTAssertEqual(LayoutMode(size: CGSize(width: 400, height: 575)), .tall, "575pt is not short")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 559, height: 500)), .short, "559pt is too narrow for side by side")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 560, height: 500)), .wide)
        XCTAssertEqual(LayoutMode(size: CGSize(width: 720, height: 600)), .wide, "aspect exactly 1.2")
        XCTAssertEqual(LayoutMode(size: CGSize(width: 719, height: 600)), .tall, "aspect just under 1.2")
        XCTAssertEqual(LayoutMode(size: .zero), .tall, "unmeasured space keeps the tall layout")
    }

    /// iPhone Duo open: a 24pt fold down the middle of a 951 × 629pt screen.
    func testVerticalFoldSplitsSpaceIntoPages() {
        let space = AvailableSpace(
            size: CGSize(width: 951, height: 629),
            divisions: [CGRect(x: 463.5, y: -20, width: 24, height: 669)]
        )
        XCTAssertEqual(space.division, .vertical(band: 463.5...487.5))
        XCTAssertEqual(space.pages?.leading, CGRect(x: 0, y: 0, width: 463.5, height: 629))
        XCTAssertEqual(space.pages?.trailing, CGRect(x: 487.5, y: 0, width: 463.5, height: 629))
        XCTAssertEqual(space.pages?.spacing, 24)
        XCTAssertNil(space.upperPage)

        // A camera region reaching into a page's top half moves that page down;
        // one inside the safe area (above the space) moves nothing.
        let withCamera = AvailableSpace(
            size: CGSize(width: 951, height: 629),
            divisions: [CGRect(x: 463.5, y: 0, width: 24, height: 629)],
            occlusions: [CGRect(x: 884, y: 9, width: 37, height: 37), CGRect(x: 400, y: -40, width: 37, height: 37)]
        )
        XCTAssertEqual(withCamera.pages?.trailing, CGRect(x: 487.5, y: 46, width: 463.5, height: 583))
        XCTAssertEqual(withCamera.pages?.leading.minY, 0)
    }

    /// iPhone Duo propped: the fold runs side to side; screens keep their tall
    /// layout and only the upper/lower pages are offered.
    func testHorizontalFoldOffersUpperAndLowerPages() {
        let space = AvailableSpace(
            size: CGSize(width: 669, height: 911),
            divisions: [CGRect(x: 0, y: 443.5, width: 669, height: 24)]
        )
        XCTAssertEqual(space.division, .horizontal(band: 443.5...467.5))
        XCTAssertNil(space.pages)
        XCTAssertEqual(space.upperPage, CGRect(x: 0, y: 0, width: 669, height: 443.5))
        XCTAssertEqual(space.lowerPage, CGRect(x: 0, y: 467.5, width: 669, height: 443.5))
    }

    func testFoldOutsideOrAtTheEdgeLeavesSpaceUndivided() {
        let size = CGSize(width: 463, height: 629)
        XCTAssertNil(AvailableSpace(size: size).division, "closed, standard iPhones, iPad")
        XCTAssertNil(
            AvailableSpace(size: size, divisions: [CGRect(x: 463, y: 0, width: 24, height: 629)]).division,
            "Split View window beside the fold"
        )
        XCTAssertNil(
            AvailableSpace(size: size, divisions: [CGRect(x: 451, y: 0, width: 24, height: 629)]).division,
            "fold overlapping the window's edge leaves no room on one side"
        )
    }

    func testFittedEntryPanelHeightFollowsPlayerCount() {
        XCTAssertEqual(ScoreEntrySheet.fittedPanelHeight(playerCount: 2), 430)
        XCTAssertEqual(ScoreEntrySheet.fittedPanelHeight(playerCount: 3), 480)
        XCTAssertEqual(ScoreEntrySheet.fittedPanelHeight(playerCount: 4), 480)
        XCTAssertEqual(ScoreEntrySheet.fittedPanelHeight(playerCount: 6), 530)
        XCTAssertEqual(ScoreEntrySheet.fittedPanelHeight(playerCount: 8), 580)
    }
}
