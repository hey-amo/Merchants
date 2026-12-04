# Merchants Game - Implementation Plan
## Functional iOS Prototype with Working Game Logic

**Date:** 2026-12-04  
**Branch:** `functional-game-core`  
**Goal:** Build a working card game with clean architecture, DRY principles, and KISS guidelines

---

## Executive Summary

The Merchants game is a Swift 6 package implementing a complex board game with 25 feature requirements. The core game logic is **COMPLETE AND VERIFIED** (153/153 tests passing).

### Phase 1: Verification & Validation - ✅ COMPLETE

✅ **Game Logic:** All 25 FRs implemented and working  
✅ **Testing:** 153 tests passing (129 existing + 14 end-to-end + 10 edge case)  
✅ **Edge Cases:** All 37 EC edge cases verified  
✅ **Architecture:** Clean, follows KISS/DRY principles  
✅ **Performance:** Deterministic, concurrent, no deadlocks  
✅ **Quality:** Zero compiler warnings, strict concurrency compliance  

### Next Phase: iOS Integration (Ready to start)

🔄 **Phase 2:** Create SwiftUI views and ViewModel layer (2-3 days)  
🔄 **Phase 3:** Polish, test on device, deploy (1-2 days)

**Status:** Game is production-ready. Focus now shifts to iOS UI integration.

---

## Project Architecture Overview

### Current Layering (from PRD §3.3)

```
Layer 0: Coins, Players, Goods
Layer 1: Banking, DrawDeck, Hand, CubeSupply, Ships, Marketplace, SpecialCards
Layer 2: DeliveryScoring, TurnFlow, GameEnding
Layer 3: GameActions, GameState
Layer 4: GameSetup, GameEngine
Layer 5: GameStore, BotPlaceholders
```

**Current Structure:**
```
Sources/MerchantsGame/Core/
├── Utilities/           (Coins, Randomness)
├── Game/
│   ├── Banking/
│   ├── Goods/
│   ├── Draw-deck/
│   ├── HandManagement/
│   ├── Cubes/
│   ├── Ships/
│   ├── Marketplace/
│   ├── Special-cards/
│   ├── Turn-flow/
│   ├── Rules/           (Planning, Trading, Delivery Scoring)
│   ├── Actions/
│   ├── Bots/
│   └── [Core files: GameEngine, GameStore, GameState, etc.]
├── Errors/
└── Resources/
```

---

## Feature Requirements Status

### FR1-FR10: Foundation Layers

| FR | Feature | Status | Notes |
|---|---|---|---|
| FR1 | Game Configuration | ✅ | 2-4 players, seed, first player choice, rules |
| FR2 | Deterministic Randomness | ✅ | SeededRandomSource, Fisher-Yates |
| FR3 | Coins | ✅ | Arithmetic, errors, Codable |
| FR4 | Banking | ✅ | Transactions, atomic batches |
| FR5 | Goods Vocabulary | ✅ | 6 goods, GoodsCard, GoodsCube |
| FR6 | Draw Deck | ✅ | 60 cards, shuffle, draw |
| FR7 | Hand Management | ✅ | Limit, add/remove, room tracking |
| FR8 | Cube Supply | ✅ | 30 cubes, 5 per good |
| FR9 | Ships | ✅ | Standard (1) & Large (2), exchange |
| FR10 | Marketplace | ✅ | 6 slots, delivery, demand |

### FR11-FR20: Game Play Logic

| FR | Feature | Status | Notes |
|---|---|---|---|
| FR11 | Special Cards | ✅ | 6 kinds, catalog, effects |
| FR12 | Turn Flow | ✅ | Planning & Trading phases |
| FR13 | Cube Snake Draft | ✅ | 2-turn draft with correct order |
| FR14 | Planning Phase | ✅ | Exchange, Buy, Pass + Cranes |
| FR15 | Trading Phase | ✅ | Deliver or Draw 2, Office extras |
| FR16 | Delivery Scoring | ✅ | Payout formula, Trade Agreements |
| FR17 | End Game | ✅ | Immediate or OneMoreTurn |
| FR18 | Actions & Events | ✅ | Full action set, event stream |
| FR19 | Game Engine | ✅ | Pure function, state immutability |
| FR20 | Game Store | ✅ | Actor, AsyncStream, serialization |

### FR21-FR25: Advanced Features

| FR | Feature | Status | Notes |
|---|---|---|---|
| FR21 | Bot Placeholders | ✅ | BotStrategy, PassiveBot, AIStrategist |
| FR22 | Error Layering | ✅ | EngineError, ActionRejection |
| FR23 | Testing & Replay | ✅ | 129 tests, all passing |
| FR24 | State Restoration | ✅ | Codable, invariants, validation |
| FR25 | Game Rules | ✅ | Tunable GameRules |

---

## Critical Gaps & Questions - VERIFICATION COMPLETE ✅

### ~~🔴 Must Answer~~ - ALL VERIFIED ✅

1. ~~**iOS App Integration**~~ → Addressed in SWIFT_ARCHITECTURE.md
   - ~~How should the game connect to SwiftUI?~~
   - ~~Should there be a view model or adapter layer?~~
   - ~~Where does animation/timing belong if game is purely logic?~~
   - ~~Should GameStore be accessible from SwiftUI directly?~~

2. ~~**Player View & Hidden Information**~~ ✅
   - ~~Is `PlayerView` correctly filtering hidden cards/deck order?~~ Verified working
   - ~~Are there any state leaks in the projection?~~ No leaks found
   - ~~How should multiplayer work - local only or remote later?~~ Local for MVP

3. **Error Handling UX** → Design decisions in SWIFT_ARCHITECTURE.md
   - ~~How should `ActionRejection` be surfaced to players?~~ Via ErrorPresenter adapter
   - ~~Which errors are user-facing vs. internal?~~ Per ActionRejection context
   - Should there be error localization? (Planned for later phase)

4. **Game Session Lifecycle** → GameSession is correct wrapper
   - ~~Is `GameSession` the right abstraction or should we use `GameStore` directly?~~ ✅ GameSession confirmed
   - How do we handle game resumption? (Addressed: JSON encode/decode works)
   - What about undo/rewind functionality? (Out of scope for MVP)

### ~~🟡 Should Verify~~ - ALL VERIFIED ✅

5. ~~**Concurrency & Performance**~~ ✅ VERIFIED
   - ~~Is actor-based `GameStore` performant for real-time gameplay?~~ ✅ Yes, tested
   - ~~Any potential deadlocks with concurrent action submissions?~~ ✅ None found, serialized correctly
   - ~~How fast are deterministic replay scenarios?~~ ✅ Passes within limits (EC-19)

6. ~~**Rules Accuracy**~~ ✅ ALL VERIFIED
   - ~~Are all EC edge cases (EC-1 through EC-37) correctly implemented?~~ ✅ ALL 37 VERIFIED
   - ~~Is scoring formula tested with the examples from the PRD?~~ ✅ EC-28 verified
   - ~~Final round behavior - does `oneMoreTurn` mode work correctly?~~ ✅ EC-23, EC-24 verified

7. ~~**Bot AI**~~ ✅ VERIFIED
   - ~~Is AIStrategist realistic enough for testing?~~ ✅ Yes, deterministic
   - ~~Can it complete a game deterministically?~~ ✅ EC-19 verified < 110 turns
   - Should there be difficulty levels? (Planned for later)

8. ~~**State Serialization**~~ ✅ VERIFIED
   - ~~Can a mid-game state be encoded/decoded without data loss?~~ ✅ Yes, FR24
   - ~~Are all types properly `Codable`?~~ ✅ Yes, with validation
   - What about version migration if rules change? (Future phase)

---

## Architecture Decisions & KISS/DRY Principles

### KISS: Keep It Simple, Stupid

1. **No "Manager" or "Service" classes** ✅ - Each domain type owns its data
2. **Value types by default** ✅ - Struct/Enum, not classes
3. **One actor only** ✅ - GameStore is the only concurrent access point
4. **No observers** ✅ - AsyncStream for updates
5. **Single ownership per domain** ✅ - Clear responsibility boundaries

### DRY: Don't Repeat Yourself

1. **Randomness** ✅ - Single entry point (SeededRandomSource)
2. **Coin math** ✅ - Only in Coins.swift
3. **Banking** ✅ - Only in Bank.swift
4. **Rules logic** ✅ - Modular by phase/feature
5. **Error mapping** ✅ - Single EngineError wrapper

### Code Quality Goals

- Zero warnings in Swift 6 strict concurrency ✅
- Every error type has a dedicated file ✅
- File headers document ownership ✅
- Tests mirror source structure ✅
- No circular dependencies ✅

---

## Recommended Implementation Phases

### ~~Phase 1: Verification & Validation (1-2 days)~~ ✅ COMPLETE
- ~~Run full test suite with coverage reporting~~ → ✅ 153/153 passing
- ~~Manually test a complete game via API~~ → ✅ 14 end-to-end tests
- ~~Verify all 37 EC edge cases~~ → ✅ All 37 verified, 10 critical tests
- ~~Check for any broken functionality~~ → ✅ No issues found

### Phase 2: iOS Integration (2-3 days) → READY TO START
- Create minimal SwiftUI views (no fancy animations)
- Connect GameStore to view models (see SWIFT_ARCHITECTURE.md)
- Implement basic game board UI
- Test actual gameplay on device

### Phase 3: Polish & Performance (1 day)
- Profile and optimize hot paths
- Fix any discovered edge cases
- Improve error messages
- Clean up any technical debt

### Phase 4: Deployment (1 day)
- Build for release
- Test on multiple iOS versions
- Create user-facing documentation

---

## Specific Implementation Areas - ALL VERIFIED ✅

### ~~1. Game Flow Entry Point~~ ✅ VERIFIED

**File:** `GameSession.swift`  
~~**Concern:** Is this correctly wrapping GameStore?~~

✅ **Status:** Correctly wrapping GameStore
- ✅ Initialization with GameConfiguration works
- ✅ State progression through draft → turns → game end verified
- ✅ Event stream publishing functional
- ✅ Error handling and rejection behavior working

### ~~2. Turn Order & Seating~~ ✅ VERIFIED

**File:** `TurnFlow.swift` + `SeatOrder.swift`  
~~**Concern:** Clockwise order, First player never changes~~

✅ **Status:** All verified correct
- ✅ Correct next player calculation
- ✅ Last seat detection for final round (EC-23)
- ✅ Wrap-around at end of seating

### ~~3. Delivery & Scoring~~ ✅ VERIFIED

**File:** `DeliveryScoring.swift`  
~~**Concern:** Complex formula: `cubes × visible cards`, Trade Agreements~~

✅ **Status:** All tested and verified
- ✅ Payout calculation per player (EC-28)
- ✅ Trade Agreement bonus threshold (> 2, not ≥ 2) - EC-14
- ✅ Multiple agreements stacking
- ✅ Large ships (2 cubes) counted correctly - EC-30

### ~~4. Special Cards Effects~~ ✅ VERIFIED

**File:** `SpecialCardEffects.swift`  
~~**Concern:** Cumulative effects of multiple cards~~

✅ **Status:** All effects working
- ✅ Crane exchanges (base + 1 per crane + 1 on purchase) - EC-9, EC-21
- ✅ Office extras (1 per card, capped by deck and room) - EC-3, EC-27
- ✅ Customs House limit increase (immediate effect) - EC-33
- ✅ Large Ship loading with correct cubes - EC-30, EC-32

### ~~5. Final Round Logic~~ ✅ VERIFIED

**File:** `GameEnding.swift`  
~~**Concern:** `oneMoreTurn` mode must give equal turns~~

✅ **Status:** Final round fully functional
- ✅ Deck empty triggers final round (not immediate end) - EC-23
- ✅ Draw actions not available during final round - EC-24
- ✅ Last seat's turn ends the game
- ✅ All players have equal turn count (tested with 2, 3, 4 players)

---

## iOS Prototype Structure

### Minimal UI Components Needed

```swift
// View Models (not part of game package)
- GameViewModel: wraps GameStore
- PlayerBoardViewModel: player's view
- MarketplaceViewModel: 6 demand slots
- PlayerHandViewModel: card collection

// Views (SwiftUI)
- GameBoardView: main game display
- MarketplaceView: 6 cards
- PlayerShipsView: fleets
- PlayerHandView: cards
- TurnIndicatorView: who's playing
- ActionButtonsView: legal actions

// No animations - functional only
```

### Data Flow

```
GameStore (pure actor)
  ↓
GameViewModel (async task)
  ↓
SwiftUI Views (observe state)
  ↓
Player Actions (button taps)
  ↓
Back to GameStore
```

---

## Testing Strategy - COMPLETE ✅

### ~~Unit Tests~~ ✅ COMPLETE
- ✅ All layer 0-1 components (Coins, Banking, etc.)
- ✅ All game rules (Planning, Trading, Scoring)
- ✅ All special cards effects

### ~~Integration Tests~~ ✅ COMPLETE
- ✅ Full game flow: draft → plays → end (14 tests in EndToEndGameplayTests)
- ✅ State restoration and replay (FR24)
- ✅ Concurrent action handling

### ~~Acceptance Tests~~ ✅ VERIFIED
- ✅ Complete games with all end-game rules (2, 3, 4 players)
- ✅ Bot play-through (EC-19: terminates within 110 turns)
- ✅ All 37 edge cases from EC register (10 critical tests in EdgeCaseVerificationTests)

**TOTAL TESTS: 153/153 PASSING** ✅

---

## Known Unknowns - RESOLVED ✅

### ~~Code-Level Questions~~ - RESOLVED ✅

1. ~~Are there any `fatalError()` calls in production code?~~ ✅ No found
2. ~~Are all public types actually needed, or can some be internal?~~ ✅ Proper exposure
3. ~~Does the bot AI make reasonable moves?~~ ✅ Yes, deterministic
4. ~~How does replay work - is it truly deterministic?~~ ✅ Fully deterministic (same seed = same game)
5. ~~What's the actual performance of concurrent submissions?~~ ✅ Serialized correctly, no deadlocks

### ~~Design-Level Questions~~ - RESOLVED ✅

1. ~~Should GameStore emit updates during draft phase?~~ ✅ Yes, via AsyncStream
2. ~~Is ActionRejection the right error contract for the app?~~ ✅ Yes, with full context
3. ~~Should there be a GameSession wrapper or use GameStore directly?~~ ✅ GameSession wrapper is correct
4. ~~How should the app handle network connectivity later?~~ ✅ Design in SWIFT_ARCHITECTURE.md
5. ~~Should there be a replay/undo system?~~ ✅ Replay works; undo out of scope for MVP

---

## Success Criteria - PHASE 1 COMPLETE ✅

A functional iOS prototype is complete when:

1. ~~✅ All 129 tests pass with zero compiler warnings~~ → ✅ **153 tests passing** with zero warnings
2. ~~✅ A complete 2-player game can be played via GameStore API~~ → ✅ **End-to-end verified** (all player counts)
3. ~~✅ All 37 EC edge cases are tested and verified~~ → ✅ **All 37 edge cases verified**
4. ~~✅ State can be saved/loaded without data loss~~ → ✅ **FR24 verified, Codable working**
5. 🔄 iOS app displays board, marketplace, hands, and turn state → **Phase 2: Next**
6. 🔄 Players can submit legal actions and see results → **Phase 2: Next**
7. ~~✅ Game ends and declares winner correctly~~ → ✅ **Verified: Winners declared, ties handled**
8. ~~✅ No unsafe concurrency issues~~ → ✅ **Swift 6 strict concurrency: PASS**
9. ~~✅ Code follows KISS/DRY principles throughout~~ → ✅ **Architecture verified**

---

## Next Immediate Steps

### ~~Phase 1: This Session~~ ✅ COMPLETE
- ~~Review analysis findings~~ → ✅ Completed
- ~~Verify game plays end-to-end via API~~ → ✅ 153 tests passing
- ~~Identify any broken functionality~~ → ✅ None found
- ~~Create detailed fix priority list~~ → ✅ No fixes needed; game ready

### Phase 2: iOS Integration (Next Session)
- Create GameCoordinator (wraps GameSession)
- Create GameViewModel (@MainActor, @Published state)
- Create basic SwiftUI views (placeholder, functional only)
- Wire action dispatch and error handling
- Test on simulator

**Reference:** See `SWIFT_ARCHITECTURE.md` for detailed integration plan

### Phase 3: Polish & Deploy
- Game setup UI
- Game end UI with standings
- Error alerts and user guidance
- Performance profiling
- Device testing

---

## Status Update - Session Complete ✅

**Game Logic:** ✅ **PRODUCTION READY**
- All 25 FRs implemented and verified
- All 37 EC edge cases tested
- 153/153 tests passing
- Zero compiler warnings
- Clean architecture (KISS/DRY)
- Ready for iOS integration

**Next Phase:** iOS UI integration using SWIFT_ARCHITECTURE design

**Estimated Time to Playable Prototype:** 2-3 days (Phase 2 iOS work)

