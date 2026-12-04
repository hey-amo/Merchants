# SwiftUI Prototype - Strategic Implementation Plan
## Build End-to-End iOS App by EOD

**Timeline:** Today (by EOD)  
**Goal:** Functional iOS app - launch → setup → draft → play → winner

---

## Architecture: Layered Without Touching Core

```
┌─────────────────────────────────────────┐
│   iOS App Target (NEW - MerchantsApp)   │
│   ├── App.swift (entry point)           │
│   ├── Screens/                          │
│   │   ├── GameSetupScreen.swift         │
│   │   ├── CubeDraftScreen.swift         │
│   │   ├── GameBoardScreen.swift         │
│   │   └── GameOverScreen.swift          │
│   ├── Components/                       │
│   │   ├── MarketplaceView.swift         │
│   │   ├── PlayerHandView.swift          │
│   │   ├── PlayerShipsView.swift         │
│   │   ├── ActionButtonsView.swift       │
│   │   └── CoinsDisplayView.swift        │
│   └── ViewModels/                       │
│       ├── GameCoordinator.swift         │
│       ├── GameViewModel.swift           │
│       └── Adapters.swift                │
│                                         │
└─────────────────────────────────────────┘
              ↓ imports
┌─────────────────────────────────────────┐
│   MerchantsGame Package (UNCHANGED)     │
│   • Pure game logic                     │
│   • Zero UI dependencies                │
│   • 153 tests passing                   │
└─────────────────────────────────────────┘
```

**Key:** App target is NEW, game package untouched.

---

## User Journey Definition

### Journey 1: Setup Phase (5 mins)
```
App Launch
  ↓
Main Menu
  ↓
"New Game" button
  ↓
Input Player Count (2, 3, 4)
  ↓
Confirm → GameSession created
  ↓
Start Cube Draft
```

### Journey 2: Cube Snake Draft (3 mins)
```
"Draft" Screen
  ├─ Cube Supply display (6 colors × 5 cubes each)
  ├─ Current Player indicator
  ├─ Ships to load (2 starting ships)
  ├─ Legal actions list (which cube, which ship)
  └─ Select → Load → Next Player
      ↓
Repeat until all players have 2 cubes
  ↓
"Draft Complete, Begin Game"
```

### Journey 3: Main Game Loop (15-30 mins)
```
"Game Board" Screen
  ├─ Top: Current Player indicator + Coin balance
  ├─ Middle: Marketplace (6 cards displayed)
  ├─ Left: Your Fleet (ships with cubes)
  ├─ Right: Your Hand (cards by color)
  └─ Bottom: Action Buttons
      ├─ Planning Phase Actions:
      │  ├─ Exchange Cube
      │  ├─ Buy Special Card
      │  └─ Pass
      └─ Trading Phase Actions:
         ├─ Deliver Cards
         ├─ Draw 2
         └─ Skip (if deck empty)
              ↓
Display result of action
Display scoring if delivery
Show updated state
  ↓
Next Player's Turn
```

### Journey 4: Game End (1 min)
```
"Game Over" Screen
  ├─ Winner(s) displayed prominently
  ├─ Final standings (all players + coins)
  ├─ "Play Again" button
  └─ "Main Menu" button
```

---

## Component Build Plan (By Agent)

### CRITICAL PATH (Must build first - blocks others)

**1. GameCoordinator** ⏰ URGENT
- Wraps GameSession (the game logic entry point)
- Manages app-level state
- Provides current state to ViewModels
- Bridges game events to SwiftUI updates

**2. GameViewModel** ⏰ URGENT
- @MainActor, @ObservableObject
- Publishes currentState (from GameCoordinator)
- publishedLegalActions (for button generation)
- Sends actions to GameCoordinator
- Handles errors from ActionRejection

**3. App.swift (Entry Point)** ⏰ URGENT
- Simple: GameCoordinator → ContentView
- Sets up the app environment

### SCREENS (Build in parallel after critical path)

**4. GameSetupScreen** (Parallel task 1)
- Input: Player count selector (2, 3, 4 buttons)
- Action: Create GameSession, transition to draft

**5. CubeDraftScreen** (Parallel task 2)
- Display: Cube supply (simple grid, 30 circles)
- Display: Current player name
- Display: Ships needing loading (2 per player)
- Action buttons: Generated from legalActions
- Logic: Send draftCube action, update state

**6. GameBoardScreen** (Parallel task 3 - most complex)
- 4-part layout:
  - Top: Player info (name, coins, current phase)
  - Center: Marketplace (6 card slots, numbered 0-5)
  - Left: Fleet display (ships + cube counts)
  - Right: Hand display (cards by color, counts)
  - Bottom: Action buttons (planning or trading actions)

**7. GameOverScreen** (Parallel task 4)
- Display: Winners
- Display: Final standings table
- Buttons: "Play Again", "Menu"

### COMPONENTS (Build as dependencies needed)

**8. MarketplaceView** (needed by GameBoardScreen)
- 6 slots, each showing card count
- Simple: Grid of 6 rectangles with numbers

**9. PlayerHandView** (needed by GameBoardScreen)
- Horizontal list of 6 colors
- Each shows count
- Tap-to-select for delivery

**10. PlayerShipsView** (needed by GameBoardScreen)
- List of ships for current player
- Each shows: Ship type (std/large), Loaded cubes + colors

**11. ActionButtonsView** (needed by GameBoardScreen)
- Generated from legalActions
- One button per action
- Shows action description
- Sends to GameViewModel on tap

**12. CoinsDisplayView** (needed by GameBoardScreen)
- Simple: Show current player's coins + balance table of all

---

## Implementation Order (Sequential phases)

### Phase A: Critical Foundation (2 hours) 🏗️
1. Create iOS app target `MerchantsApp`
2. Add dependency on `MerchantsGame` package
3. Build GameCoordinator
4. Build GameViewModel  
5. Build App.swift entry point
6. **Checkpoint:** App launches with mock data

### Phase B: Setup Flow (1 hour) 🎮
1. Build GameSetupScreen
2. Build GameOverScreen
3. Connect coordinator to screens
4. **Checkpoint:** Can select player count → draft screen appears

### Phase C: Draft + Components (2 hours) ✏️
1. Build MarketplaceView (placeholder)
2. Build PlayerShipsView  
3. Build PlayerHandView
4. Build ActionButtonsView
5. Build CubeDraftScreen
6. **Checkpoint:** Can select cubes → draft progresses

### Phase D: Main Game (2 hours) 🎲
1. Build CoinsDisplayView
2. Build GameBoardScreen (layout)
3. Wire all components
4. Connect legalActions to buttons
5. Test full game flow
6. **Checkpoint:** Full game playable

### Phase E: Polish (1 hour) ✨
1. Fix any missing state updates
2. Add loading indicators if needed
3. Error messages for rejections
4. Final testing

**Total:** ~8 hours of work

---

## Component Dependencies Graph

```
App.swift
  ↓
GameCoordinator (pure, no UI)
  ↓ used by
GameViewModel (@MainActor, Observable)
  ↓ used by
GameSetupScreen → (GameBoardScreen | CubeDraftScreen | GameOverScreen)
  ↓
GameBoardScreen
  ├─ ActionButtonsView (depends on legalActions)
  ├─ MarketplaceView (simple grid)
  ├─ PlayerShipsView (depends on fleet data)
  ├─ PlayerHandView (depends on hand data)
  └─ CoinsDisplayView (depends on bank data)
```

---

## Agent Assignment Strategy

### Agent 1: Critical Foundation (Foreground - Blocking)
- Task: Build GameCoordinator + GameViewModel + App.swift
- Blocking: Everything else depends on this
- Expected: 1 hour
- Verification: App launches, compiles, runs

### Agents 2-5: Parallel Screen Building (Background)
- Agent 2: GameSetupScreen + GameOverScreen
- Agent 3: CubeDraftScreen + MarketplaceView
- Agent 4: PlayerShipsView + PlayerHandView  
- Agent 5: GameBoardScreen + ActionButtonsView + CoinsDisplayView

After Agent 1 completes, Agents 2-5 start in parallel.

---

## Success Definition

✅ By EOD:
- [ ] App builds in Xcode
- [ ] App runs in simulator
- [ ] Can see main menu
- [ ] Can select player count
- [ ] Can draft cubes (all players)
- [ ] Can play full game (planning → trading → end)
- [ ] Can see game board update with each action
- [ ] Can see winner when game ends
- [ ] No crashes
- [ ] Can play again (loop back to menu)

---

## Code Organization

```
MerchantsApp/ (NEW iOS App Target)
├── MerchantsApp.swift               (main entry)
├── App/
│   ├── Coordinator.swift            (GameCoordinator)
│   └── ViewModel.swift              (GameViewModel)
├── Screens/
│   ├── GameSetupScreen.swift
│   ├── CubeDraftScreen.swift
│   ├── GameBoardScreen.swift
│   └── GameOverScreen.swift
├── Components/
│   ├── MarketplaceView.swift
│   ├── PlayerHandView.swift
│   ├── PlayerShipsView.swift
│   ├── ActionButtonsView.swift
│   └── CoinsDisplayView.swift
└── Modifiers/
    └── CommonStyles.swift           (if needed)
```

**Zero changes to MerchantsGame package** ✅

---

## Notes for Agents

1. **NO async/await in Views** - Use @StateObject, @State, @Published
2. **GameViewModel does all async work** - Views are dumb
3. **Keep Views simple** - Just render data, dispatch actions
4. **Action format:** `try await gameCoordinator.send(action)`
5. **State updates automatic** via @Published from GameViewModel
6. **No complex layouts** - Use VStack/HStack, basic grids
7. **Reuse existing SwiftUI components** - If not found, create minimal new ones
8. **Text-only UI** - No images, icons, animations for now
