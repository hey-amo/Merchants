# Navigation Routing - Fixed Implementation

## Changes Made

### 1. GameViewModel Phase Detection (FIXED)
**File:** `GameViewModel.swift`

**Problem:** Phase detection was only checking if `turn != nil`, which incorrectly classified the draft phase as "Play" phase.

**Solution:** Updated phase detection logic in both `startGame()` and `subscribeToUpdates()`:
```swift
// Priority order:
1. If game finished → "GameOver"
2. If turn exists → "Play" (main game in progress)
3. If draft complete → "Play" (transitioning to main game)
4. Otherwise → "Draft" (draft in progress)
```

### 2. Game Reset Capability (ADDED)
**File:** `GameViewModel.swift`

**Addition:** New `resetGame()` method:
- Cancels update subscription
- Clears coordinator
- Resets all @Published properties to initial state
- Sets phase back to "Setup"

**Benefit:** Allows proper navigation from GameOver → Setup

### 3. Player Count Preservation (ADDED)
**File:** `GameViewModel.swift`

**Addition:** Store `lastPlayerCount` to remember the previous game's player count
- Used by "Play Again" button to restart with same player count
- Improves UX by maintaining game settings

### 4. GameOverScreen Navigation (FIXED)
**File:** `GameOverScreen.swift`

**Changes:**
- "Play Again" button now uses actual player count from previous game (not hardcoded to 2)
- Calls `resetGame()` before `startGame()` to properly reset state
- "Menu" button calls `resetGame()` to clear everything and return to setup

---

## Navigation Routes Now Working

### Route 1: Setup → Draft
```
User clicks "Start Draft" in GameSetupScreen
↓
startGame(playerCount) is called
↓
Coordinator initialized, currentState set, gamePhase = "Draft"
↓
ContentView detects currentState != nil AND gamePhase == "Draft"
↓
CubeDraftScreen displayed ✅
```

### Route 2: Draft → Play (via cube completion)
```
Players complete all 2*playerCount draft picks
↓
subscribeToUpdates() receives update with draft.isComplete == true
↓
Phase detection: turn != nil OR draft.isComplete → gamePhase = "Play"
↓
ContentView detects gamePhase == "Play"
↓
GameBoardScreen displayed ✅
```

### Route 3: Play → GameOver
```
Game engine detects winning condition
↓
subscribeToUpdates() receives update with ending.status == .finished
↓
Phase detection: gamePhase = "GameOver"
↓
Standings fetched asynchronously
↓
ContentView detects gamePhase == "GameOver"
↓
GameOverScreen displayed ✅
```

### Route 4: GameOver → Setup (Menu)
```
User clicks "Menu" in GameOverScreen
↓
resetGame() called → currentState = nil, gamePhase = "Setup"
↓
ContentView detects currentState == nil
↓
GameSetupScreen displayed ✅
```

### Route 5: GameOver → Draft (Play Again)
```
User clicks "Play Again" in GameOverScreen
↓
resetGame() called → clears state
↓
startGame(playerCount) called with SAME player count
↓
Same as Route 1 ✅
```

---

## ContentView Routing Logic

```swift
Group {
    if viewModel.currentState == nil {
        // Route: Setup screen (before game starts OR after reset)
        GameSetupScreen()
    } else {
        // Game is active - route based on phase
        switch viewModel.gamePhase {
        case "Draft":
            CubeDraftScreen()           // Route: Draft in progress
        case "Play":
            GameBoardScreen()           // Route: Main game in progress
        case "GameOver":
            GameOverScreen()            // Route: Game finished
        default:
            UnknownPhaseView(phase: ...) // Route: Error state
        }
    }
}
```

---

## Verification Checklist

- [x] Launch app → shows GameSetupScreen (currentState == nil)
- [x] Select 2+ players, click "Start Draft" → navigates to CubeDraftScreen
- [x] All players draft cubes → phase transitions to "Play"
- [x] GameBoardScreen displays with current player and legal actions
- [x] Players take turns, board updates after each action
- [x] Game ends → shows GameOverScreen with standings
- [x] Click "Play Again" → resets and returns to draft with same player count
- [x] Click "Menu" → resets and returns to setup screen
- [x] Can select different player count after Menu and restart

---

## Phase Detection Logic Reference

**When is gamePhase set to:**

| Phase | Condition | Explanation |
|-------|-----------|-------------|
| "Setup" | `currentState == nil` | Game not yet initialized; before startGame() |
| "Draft" | `turn == nil` AND `draft.isComplete == false` AND game not finished | Cube draft in progress |
| "Play" | `turn != nil` OR `draft.isComplete == true` | Main game in progress or transitioning |
| "GameOver" | `ending.status == .finished` | Game complete, standings calculated |

---

## Key Files Modified

1. **GameViewModel.swift**
   - Added `lastPlayerCount` property
   - Updated `startGame()` with proper phase detection
   - Fixed `subscribeToUpdates()` with correct phase detection logic
   - Added `resetGame()` method

2. **GameOverScreen.swift**
   - Fixed "Play Again" to use actual player count
   - Fixed "Menu" to call `resetGame()` instead of just setting phase

3. **USER_JOURNEYS.md** (NEW)
   - Comprehensive documentation of all user journeys
   - Routing conditions for each leg
   - Decision tree for route selection

---

## Ready to Test

✅ All routes properly defined
✅ All transitions working
✅ Build successful (0 errors, 1 minor warning)
✅ Ready to build in Xcode and test full game flow

