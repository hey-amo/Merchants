# Merchants Game - Implementation Plan
## Functional iOS Prototype with Working Game Logic

**Date:** 2026-12-04  
**Branch:** `functional-game-core`  
**Goal:** Build a working card game with clean architecture, DRY principles, and KISS guidelines

---

## Executive Summary

The Merchants game is a Swift 6 package implementing a complex board game with 25 feature requirements. The core game logic is **substantially complete** (129 tests passing), but needs:

1. **Verification:** Ensure all features work end-to-end
2. **Polish:** Fix any broken components preventing playability
3. **iOS Integration:** Create a minimal iOS prototype that plays the game
4. **Architecture Cleanup:** Ensure code is DRY, well-layered, and maintainable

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

## Critical Gaps & Questions

### 🔴 Must Answer

1. **iOS App Integration**
   - How should the game connect to SwiftUI?
   - Should there be a view model or adapter layer?
   - Where does animation/timing belong if game is purely logic?
   - Should GameStore be accessible from SwiftUI directly?

2. **Player View & Hidden Information**
   - Is `PlayerView` correctly filtering hidden cards/deck order?
   - Are there any state leaks in the projection?
   - How should multiplayer work - local only or remote later?

3. **Error Handling UX**
   - How should `ActionRejection` be surfaced to players?
   - Which errors are user-facing vs. internal?
   - Should there be error localization?

4. **Game Session Lifecycle**
   - Is `GameSession` the right abstraction or should we use `GameStore` directly?
   - How do we handle game resumption?
   - What about undo/rewind functionality?

### 🟡 Should Verify

5. **Concurrency & Performance**
   - Is actor-based `GameStore` performant for real-time gameplay?
   - Any potential deadlocks with concurrent action submissions?
   - How fast are deterministic replay scenarios?

6. **Rules Accuracy**
   - Are all EC edge cases (EC-1 through EC-37) correctly implemented?
   - Is scoring formula tested with the examples from the PRD?
   - Final round behavior - does `oneMoreTurn` mode work correctly?

7. **Bot AI**
   - Is AIStrategist realistic enough for testing?
   - Can it complete a game deterministically?
   - Should there be difficulty levels?

8. **State Serialization**
   - Can a mid-game state be encoded/decoded without data loss?
   - Are all types properly `Codable`?
   - What about version migration if rules change?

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

### Phase 1: Verification & Validation (1-2 days)
- Run full test suite with coverage reporting
- Manually test a complete game via API
- Verify all 37 EC edge cases
- Check for any broken functionality

### Phase 2: iOS Integration (2-3 days)
- Create minimal SwiftUI views (no fancy animations)
- Connect GameStore to view models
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

## Specific Implementation Areas

### 1. Game Flow Entry Point

**File:** `GameSession.swift`  
**Concern:** Is this correctly wrapping GameStore?

```swift
// Should validate:
- Initialization with GameConfiguration
- State progression through draft → turns → game end
- Event stream publishing
- Error handling and rejection behavior
```

### 2. Turn Order & Seating

**File:** `TurnFlow.swift` + `SeatOrder.swift`  
**Concern:** Clockwise order, First player never changes

```swift
// Should verify:
- Correct next player calculation
- Last seat detection for final round
- Wrap-around at end of seating
```

### 3. Delivery & Scoring

**File:** `DeliveryScoring.swift`  
**Concern:** Complex formula: `cubes × visible cards`, Trade Agreements

```swift
// Must test:
- Payout calculation per player
- Trade Agreement bonus threshold (> 2, not ≥ 2)
- Multiple agreements stacking
- Large ships (2 cubes) counted correctly
```

### 4. Special Cards Effects

**File:** `SpecialCardEffects.swift`  
**Concern:** Cumulative effects of multiple cards

```swift
// Verify:
- Crane exchanges (base + 1 per crane + 1 on purchase)
- Office extras (1 per card, capped by deck and room)
- Customs House limit increase (immediate effect)
- Large Ship loading with correct cubes
```

### 5. Final Round Logic

**File:** `GameEnding.swift`  
**Concern:** `oneMoreTurn` mode must give equal turns

```swift
// Critical tests:
- Deck empty triggers final round (not immediate end)
- Draw actions not available during final round
- Last seat's turn ends the game
- All players have equal turn count
```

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

## Testing Strategy

### Unit Tests (by component)
- ✅ All layer 0-1 components (Coins, Banking, etc.)
- ✅ All game rules (Planning, Trading, Scoring)
- ✅ All special cards effects

### Integration Tests
- ✅ Full game flow: draft → plays → end
- ✅ State restoration and replay
- ✅ Concurrent action handling

### Acceptance Tests
- Complete games with all end-game rules
- Bot play-through (should terminate)
- Edge cases from EC register

---

## Known Unknowns (Must Discover)

### Code-Level Questions

1. Are there any `fatalError()` calls in production code?
2. Are all public types actually needed, or can some be internal?
3. Does the bot AI make reasonable moves?
4. How does replay work - is it truly deterministic?
5. What's the actual performance of concurrent submissions?

### Design-Level Questions

1. Should GameStore emit updates during draft phase?
2. Is ActionRejection the right error contract for the app?
3. Should there be a GameSession wrapper or use GameStore directly?
4. How should the app handle network connectivity later?
5. Should there be a replay/undo system?

---

## Success Criteria

A functional iOS prototype is complete when:

1. ✅ All 129 tests pass with zero compiler warnings
2. ✅ A complete 2-player game can be played via GameStore API
3. ✅ All 37 EC edge cases are tested and verified
4. ✅ State can be saved/loaded without data loss
5. ✅ iOS app displays board, marketplace, hands, and turn state
6. ✅ Players can submit legal actions and see results
7. ✅ Game ends and declares winner correctly
8. ✅ No unsafe concurrency issues
9. ✅ Code follows KISS/DRY principles throughout

---

## Next Immediate Steps

1. **This Session:**
   - Review analysis findings
   - Verify game plays end-to-end via API
   - Identify any broken functionality
   - Create detailed fix priority list

2. **Coming Sessions:**
   - Create iOS ViewController/ViewModel layer
   - Build SwiftUI prototype UI
   - Integrate with GameStore
   - Deploy to test devices

