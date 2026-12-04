# KNOWLEDGE GAPS & VERIFICATION CHECKLIST
## Merchants Game iOS Prototype

**Purpose:** Document specific unknowns and verification needs before iOS implementation  
**Date:** 2026-12-04

---

## 🔴 CRITICAL - MUST RESOLVE BEFORE iOS

### 1. End-to-End Game Playability

**Question:** Can a complete game be played start to finish via GameStore API?

**To Verify:**
- [ ] Create a simple test game (2 players, seeded, immediate end)
- [ ] Progress through all phases:
  - [ ] Setup ✓
  - [ ] Cube snake draft ✓
  - [ ] Turn 1: Planning phase
  - [ ] Turn 1: Trading phase
  - [ ] Turn N: Normal play
  - [ ] Deck empty → Game end
  - [ ] Winners declared
- [ ] Check all events are emitted correctly
- [ ] Verify state at each step is valid

**Files to Check:**
- `GameSession.swift` - is this the right entry point?
- `GameEngine.swift` - does apply() work for all action types?
- `GameStore.swift` - is updates() stream correct?

**Blockers:** None known, but needs end-to-end verification

---

### 2. Final Round Behavior (`oneMoreTurn` mode)

**Question:** Does the game correctly handle the "one more turn" end game rule?

**Rule (from PRD EC-23):**
> When deck empties → final round starts  
> Play continues until last seat (player before First) completes their turn  
> Everyone gets equal number of turns  
> Draw is not offered during final round  
> skipTrading action allowed when deck is empty  

**To Verify:**
- [ ] Deck empties via Draw 2
- [ ] `GameEnding.status` becomes `.finalRound`
- [ ] Player after last seat cannot take a turn
- [ ] Last seat's turn ends the game
- [ ] All players have taken N turns where N is equal for all
- [ ] Events include `.finalRoundBegan(endsAfter:)`
- [ ] Events include `.deckEmptied`

**Files to Check:**
- `GameEnding.swift` - is status correctly managed?
- `TradingPhaseRules.swift` - is Draw 2 correctly rejected in final round?
- `TurnFlow.swift` - does turn advancement stop at right point?

**Risk Level:** HIGH - complex state machine

---

### 3. Delivery Scoring Formula

**Question:** Is scoring calculated correctly for all scenarios?

**Rule (from PRD §4.1 & EC-28):**
> Payout = (player's cubes of color) × (visible cards of color in marketplace)  
> ALL players with cubes are paid, even the deliverer  
> Visible means after all placement (can cover same color)  

**Test Cases:**
- [ ] Player delivers 1 red onto non-red → 2 red visible
  - Player with 1 red cube should earn 2
  - Player with 2 red cubes should earn 4
- [ ] Player delivers 2 reds covering 1 red and 1 non-red → 3 red visible
  - Counts correctly
- [ ] No player has matching cubes → 0 transactions (EC-16)
- [ ] Trade Agreement bonus applied correctly:
  - [ ] Only if payout > 2 (strict greater, not ≥)
  - [ ] Each agreement = +2 coins
  - [ ] Applied to all players with agreements, not just deliverer
  - [ ] Multiple agreements stack: 2 × 2 = 4

**Files to Check:**
- `DeliveryScoring.swift` - main calculation
- `SpecialCardEffects.swift` - Trade Agreement bonus logic
- Tests: `DeliveryScoringTests`, `TradingPhaseTests`

**Risk Level:** MEDIUM - affects game balance

---

### 4. Special Cards Effects - Timing & Stacking

**Question:** Do all special card effects trigger at the right time?

**Cards & Effects:**

| Card | Effect | Trigger | Stacking |
|---|---|---|---|
| **Ship** | Gain 1-cube ship | On purchase, load immediately | N/A |
| **Large Ship** | Gain 2-cube ship | On purchase, load 1-2 cubes | Max 1 per player |
| **Office** | Draw +1 card per copy | When Draw 2 is taken (not Deliver) | Cumulative |
| **Crane** | +1 exchange per copy | Only during Exchange action | Cumulative |
| | *+ free exchange* | When Crane is purchased (not other cards) | 1 per purchase |
| **Trade Agreement** | +2 coins per copy | On scoring if payout > 2 | Cumulative |
| **Customs House** | Hand limit +2 | On purchase, effective immediately | Max 1 per player |

**To Verify:**
- [ ] Ship purchase loads cube from supply atomically
- [ ] Large Ship loads 1-2 cubes (both required, or all available?)
- [ ] Office doesn't trigger on Pass or Deliver (only Draw 2)
- [ ] Office extras capped by hand room AND deck remaining
- [ ] Crane exchange available only after Exchange action
- [ ] Crane purchase gives 1 free optional exchange (not more)
- [ ] No free exchange on Pass or other purchases
- [ ] Customs House increases hand limit immediately (affect same Draw 2)
- [ ] Can't buy 2nd Customs House or 2nd Large Ship

**Files to Check:**
- `SpecialCardEffects.swift` - effect calculations
- `PlanningPhaseRules.swift` - purchase logic
- `TradingPhaseRules.swift` - draw extras logic
- Tests: `SpecialCardTests`, `PlanningPhaseTests`

**Risk Level:** MEDIUM-HIGH - 6 different effects × stacking

---

### 5. Cube Exchange Rules (Planning Phase)

**Question:** Are cube exchanges correctly implemented with Cranes?

**Rules (from PRD §4.2 & EC-9, EC-21, EC-22):**

1. **Base Exchange:**
   - 1 cube, 1 ship, different color
   - Swaps with supply
   - Ship can be exchanged once per Planning phase

2. **Crane Extras:**
   - +1 exchange per Crane owned (cumulative)
   - Each on a different ship
   - Each ship max once per phase
   - Each exchange is optional

3. **Crane Purchase:**
   - Buyer gets 1 free optional exchange
   - Only when Crane is bought, not on Pass or other cards

4. **Large Ship Exchange (EC-32):**
   - Choose which of 2 cubes to exchange
   - Ship counts as "exchanged" (once per phase)

**To Verify:**
- [ ] Can exchange to same color → rejected
- [ ] Can exchange to unavailable color → rejected
- [ ] After Exchange action: N exchanges available (1 + Cranes owned)
- [ ] Each exchange picks different ship
- [ ] Same ship twice in phase → rejected
- [ ] Ship bought this turn cannot be exchanged
- [ ] Crane purchase: 1 free exchange offered immediately
- [ ] Crane purchase: free exchange is optional
- [ ] Large Ship exchange: cubeIndex parameter used correctly
- [ ] Multiple ships with correct exchange counts

**Files to Check:**
- `PlanningPhaseRules.swift` - exchange application
- `PlanningProgress.swift` - tracks exchanges taken
- `Ship.swift` - handles exchange operation
- Tests: `PlanningPhaseTests`

**Risk Level:** HIGH - intricate state tracking

---

### 6. Hand Limit & Drawing Rules

**Question:** Are hand limit and draw phase restrictions correctly implemented?

**Base Rules:**
- Hand limit: 6 cards (8 with Customs House)
- Draw 2 is only legal if hand has room for 2 cards
- If deck has < 2 cards, Draw 2 is legal if room ≥ min(2, deckCount)
- If can't draw, must Deliver (can't Pass)

**Edge Cases (EC-1 to EC-6, EC-25, EC-27):**
- [ ] Hand at 5, limit 6: Draw 2 is legal (1 room, but needs exactly 2)
- [ ] Hand at 5, draw leaves 1 card in deck: legal, draws 1
- [ ] Hand at 5, 1 Office, draw leaves 0 cards: draw 2, office extras 0
- [ ] Hand at 4, draw 2, then office extras limited by room
- [ ] After Customs House purchase: hand limit immediately increases
- [ ] Exceeded hand limit on restore → rejected (validation)

**To Verify:**
- [ ] Draw 2 rejects if room < min(2, deckCount) ✓ (test likely covers)
- [ ] Must Deliver if can't draw (no Pass option in Trading)
- [ ] Office extras never block Draw 2 (draw what's possible)
- [ ] Deck doesn't refill (EC-29)
- [ ] Restoration with hand over limit rejected

**Files to Check:**
- `TradingPhaseRules.swift` - draw legality check
- `Hand.swift` - room() calculation
- `SpecialCardEffects.swift` - office extras
- Tests: `TradingPhaseTests`, `HandTests`

**Risk Level:** MEDIUM - simple but critical for game flow

---

## 🟡 SHOULD VERIFY - Important for Quality

### 7. State Restoration & Validation

**Question:** Can a mid-game state be encoded/decoded without data loss?

**To Test:**
- [ ] Save game state at multiple points (after draft, mid-game, final round)
- [ ] Encode to JSON
- [ ] Decode back to GameState
- [ ] State before ≠ state after (verify not stale cache)
- [ ] Resume from loaded state and play further
- [ ] All invariants pass (GameInvariants.validate)

**Edge Cases:**
- [ ] Ship over capacity → rejected on decode
- [ ] Hand over limit → rejected
- [ ] 61 cards in game → rejected
- [ ] Negative balance → rejected
- [ ] Hand with duplicate PlayerID → rejected

**Files to Check:**
- `GameState.swift` - Codable impl
- `GameInvariants.swift` - validation logic
- Tests: `FR24StateRestorationTests` or similar

**Risk Level:** LOW (tests likely cover, but needs iOS integration)

---

### 8. Deterministic Replay

**Question:** Given same seed + same actions, do we get identical state?

**To Test:**
- [ ] Record a seeded game: (seed, [actions]) → finalState
- [ ] Replay: same seed, same actions → finalState'
- [ ] finalState == finalState'
- [ ] Event logs are identical

**Why it Matters:**
- Proves randomness is controlled
- Enables replays for debugging/spectating
- Proves no hidden state/timing dependencies

**Files to Check:**
- `SeededRandomSource.swift` - generator impl
- `DeckBuilder.swift` - shuffle uses RandomSource
- Tests: `ReplayTests` or `SmokeTests`

**Risk Level:** LOW (PRD requires this, tests should exist)

---

### 9. Bot AI Reasonableness

**Question:** Does AIStrategist make sensible moves?

**To Verify:**
- [ ] Delivers when marketplace is high demand
- [ ] Draws when hand is low or desk is high
- [ ] Exchanges cubes strategically
- [ ] Buys ships and special cards
- [ ] Completes a 2-player game in < 100 turns (EC-19)
- [ ] Doesn't make obviously bad moves

**Files to Check:**
- `AIStrategist.swift` - decision logic
- Tests: `AIStrategistTests` or smoke tests

**Risk Level:** LOW (not critical for MVP, can refine later)

---

### 10. Concurrency & Performance

**Question:** How fast is GameStore under typical load?

**To Measure:**
- [ ] Submit 100 sequential actions → measure time
- [ ] 10 concurrent submissions (should serialize) → measure time
- [ ] No deadlocks or race conditions
- [ ] No async/await hangs

**Files to Check:**
- `GameStore.swift` - actor impl
- Tests: `GameStoreTests` for concurrency

**Risk Level:** LOW (but good to know for iOS responsiveness)

---

## 🟢 NICE-TO-HAVE - Can Address Later

### 11. Code Coverage

- Run with coverage reporting
- Identify untested code paths
- Target > 90% coverage

### 12. Performance Profiling

- Identify hot paths
- Optimize if needed
- Benchmark large games

### 13. Error Message Quality

- Are error descriptions useful?
- Do they guide players to legal actions?
- Localization plan?

---

## Verification Checklist (By Phase)

### Phase 1: Immediate (This Session)
- [ ] Read analysis findings from agent
- [ ] Run manual end-to-end game test
- [ ] Verify deck emptying triggers final round correctly
- [ ] Test scoring with manual calculation
- [ ] Check special card effects in isolation

### Phase 2: This Week
- [ ] Run all tests with coverage reporting
- [ ] Verify all 37 EC edge cases
- [ ] State restoration roundtrip
- [ ] Deterministic replay
- [ ] Bot play-through

### Phase 3: Before iOS
- [ ] Identify any broken functionality
- [ ] Create fix priority list
- [ ] Performance baseline
- [ ] Concurrency stress test

---

## Questions by Stakeholder

### For the Implementation Team
- Which files have changed most recently?
- Are there any `TODO` or `FIXME` comments?
- What's the test failure rate on each commit?

### For Game Design
- Are the house rules (Appendix A of PRD) correctly implemented?
- Should we add difficulty levels to AIStrategist?
- Is "one more turn" the right default end-game rule?

### For iOS Team
- Should GameStore be a singleton or injected?
- How should modal/sheets handle rejected actions?
- Do we need game session persistence?

---

## Success Indicators

After this analysis session, we should have:

1. ✅ Confirmed all 129 tests pass
2. ✅ Verified end-to-end game flow
3. ✅ Identified any broken components
4. ✅ Clear priority list for fixes
5. ✅ Architecture ready for iOS integration
6. ✅ No blockers to building prototype

