# User Journeys - Merchants iOS Game

## Journey Architecture

Each journey consists of **legs** (individual screen/action steps) that advance toward an **intent** (what the user is trying to accomplish).

---

## JOURNEY 1: Setup & Game Start

**Journey Intent:** Get a new game started with selected player count

### Leg 1: App Launch
- **Route Condition:** `currentState == nil` AND `gamePhase == "Setup"`
- **Screen:** GameSetupScreen
- **User Action:** Select player count (2, 3, or 4)
- **Leg Intent:** Choose how many players will play
- **Next Trigger:** User clicks "Start Draft" button

### Leg 2: Initialization
- **Route Condition:** `currentState != nil` AND `gamePhase == "Draft"` AND `draft.isComplete == false` AND `turn == nil`
- **Screen:** CubeDraftScreen
- **System Action:** Game session created, coordinator initialized, first drafter identified
- **Leg Intent:** Transition from setup to draft phase
- **Next Trigger:** Game state updates with first drafter's turn

---

## JOURNEY 2: Cube Snake Draft

**Journey Intent:** Each player drafts cubes onto their starting ships

### Leg 1: Player's Draft Turn
- **Route Condition:** `currentState != nil` AND `gamePhase == "Draft"` AND `draft.isComplete == false` AND `turn == nil`
- **Screen:** CubeDraftScreen
- **Display:** Current player name, available cube types (6 cubes)
- **User Action:** Click a cube type to draft onto a ship
- **Leg Intent:** Select which cube good and ship to draft
- **Next Trigger:** sendAction(GameAction.draftCube) completes

### Leg 2: Draft Action Processing
- **Route Condition:** `currentState != nil` AND `gamePhase == "Draft"` AND `draft.isComplete == false` AND `turn == nil`
- **Screen:** CubeDraftScreen (no change)
- **System Action:** Coordinator processes cube draft, updates game state
- **Leg Intent:** Record the draft pick and advance to next player
- **Next Trigger:** Game state snapshot shows updated draft

### Leg 3: Draft Complete → Transition to Play
- **Route Condition:** `currentState != nil` AND `gamePhase == "Play"` AND `draft.isComplete == true` AND `turn != nil` AND `ending.status != .finished`
- **Screen:** GameBoardScreen
- **System Action:** Draft complete, TurnFlow initialized, first planning phase begins
- **Leg Intent:** Transition from draft to main game
- **Next Trigger:** Game state updates with first player's turn in planning phase

---

## JOURNEY 3: Main Gameplay

**Journey Intent:** Players take turns planning and trading for the entire game

### Leg 1: Player's Turn Begins
- **Route Condition:** `currentState != nil` AND `gamePhase == "Play"` AND `turn != nil` AND `ending.status != .finished`
- **Screen:** GameBoardScreen
- **Display:** 
  - Current player name
  - Marketplace (6 card slots)
  - Fleet (ships with cubes)
  - Hand (cards by color)
  - Coins (bank balance)
  - Action buttons (legal actions for current player)
- **Leg Intent:** See current game state and available actions
- **Next Trigger:** Player clicks an action button

### Leg 2: Player Takes Action
- **Route Condition:** `currentState != nil` AND `gamePhase == "Play"` AND `turn != nil` AND `ending.status != .finished`
- **Screen:** GameBoardScreen (no change)
- **User Action:** Click action button (Exchange, Buy, Deliver, Draw, Pass)
- **Leg Intent:** Execute a game action
- **Next Trigger:** sendAction(GameAction) completes

### Leg 3: Action Processing & Next Turn
- **Route Condition:** `currentState != nil` AND `gamePhase == "Play"` AND `turn != nil` AND `ending.status != .finished`
- **Screen:** GameBoardScreen (updates)
- **System Action:** Coordinator processes action, updates game state
- **Leg Intent:** Process action and advance turn/phase
- **Next Trigger:** Game state snapshot shows new state

### Leg 4: Repeat Until Game Over
- **Loop:** Return to Leg 1 until `ending.status == .finished`

---

## JOURNEY 4: Game End & Results

**Journey Intent:** View final standings and decide to play again

### Leg 1: Game Over Detected
- **Route Condition:** `currentState != nil` AND `gamePhase == "GameOver"` AND `ending.status == .finished`
- **Screen:** GameOverScreen
- **Display:**
  - "Game Over!" title
  - Winners (sorted by coins)
  - Final standings with all players and their coin counts
  - "Play Again" button
  - "Menu" button
- **Leg Intent:** See who won and final scores
- **Next Trigger:** User clicks "Play Again" or "Menu"

### Leg 2a: Play Again
- **Route Condition:** User clicked "Play Again"
- **System Action:** Reset game state, clear coordinator, viewModel reset
- **Leg Intent:** Start a new game
- **Next Trigger:** Return to Journey 1, Leg 1

### Leg 2b: Return to Menu
- **Route Condition:** User clicked "Menu"
- **System Action:** Reset game state, clear coordinator, viewModel reset
- **Leg Intent:** Return to setup
- **Next Trigger:** Return to Journey 1, Leg 1

---

## Route Decision Tree

```
Entry Point:
├─ currentState == nil
│  └─ gamePhase = "Setup" → GameSetupScreen
│
├─ currentState != nil
│  ├─ ending.status == .finished
│  │  └─ gamePhase = "GameOver" → GameOverScreen
│  │
│  ├─ turn == nil
│  │  ├─ draft.isComplete == false
│  │  │  └─ gamePhase = "Draft" → CubeDraftScreen
│  │  │
│  │  └─ draft.isComplete == true
│  │     └─ gamePhase = "Play" (draft just completed) → GameBoardScreen
│  │
│  └─ turn != nil
│     └─ gamePhase = "Play" → GameBoardScreen
```

---

## Route Implementation Rules

**Rule 1: Phase Detection (in GameViewModel.subscribeToUpdates)**
```
Phase Detection Order:
1. Check if game is finished → "GameOver"
2. Check if turn exists → "Play"
3. Check if draft is complete → "Play"
4. Otherwise → "Draft"
```

**Rule 2: Content View Routing (ContentView.swift)**
```
1. If currentState == nil → GameSetupScreen
2. Else switch gamePhase:
   - "Setup" → GameSetupScreen (should not reach here)
   - "Draft" → CubeDraftScreen
   - "Play" → GameBoardScreen
   - "GameOver" → GameOverScreen
   - default → UnknownPhaseView (error state)
```

**Rule 3: Action Effects**
- `startGame()` → Sets currentState, initiates coordinator, sets gamePhase from state
- `sendAction()` → Updates currentState, recalculates gamePhase from state
- Subscriptions auto-update gamePhase based on new state from updates stream

---

## Navigation Verification Checklist

- [ ] Launch → Setup (currentState == nil)
- [ ] Select players → Start (currentState != nil, phase → "Draft")
- [ ] All players draft → Transition (draft.isComplete, phase → "Play")
- [ ] Players take turns → Play phase (turn != nil, phase == "Play")
- [ ] Game ends → Game Over (ending.status == .finished, phase → "GameOver")
- [ ] Play Again → Reset (return to Setup)
- [ ] Menu → Reset (return to Setup)

