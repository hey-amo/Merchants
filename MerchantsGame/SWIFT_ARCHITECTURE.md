# SWIFT ARCHITECTURE - iOS Integration Plan

**Objective:** Connect the pure game logic to iOS UI with clean separation of concerns  
**Principles:** KISS, DRY, unidirectional data flow, no SwiftUI in game package

---

## Layer Architecture

```
┌─────────────────────────────────────────────┐
│         iOS App (MerchantsApp)              │
│  SwiftUI Views + Navigation                 │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────┴───────────────────────────┐
│   App Layer (ViewModel + Coordinators)      │
│  - GameCoordinator                          │
│  - GameViewModel                            │
│  - View State & Configuration               │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────┴───────────────────────────┐
│    Adapter Layer (Protocols & Mappers)      │
│  - GameStateMapper                          │
│  - ActionDispatcher                         │
│  - ErrorPresenter                           │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────┴───────────────────────────┐
│   GAME PACKAGE (MerchantsGame)              │
│   Pure logic, no UI, no Combine/SwiftUI     │
│  - GameStore (the only actor)               │
│  - Game rules, state, validation            │
└─────────────────────────────────────────────┘
```

---

## Module Structure

### Game Package (Existing)
```
MerchantsGame/
└── Core/
    ├── Utilities/        (Coins, Randomness)
    ├── Game/             (All logic)
    └── Errors/           (Typed errors)
```

**Key Types:**
- `GameStore` - Actor holding game state, publishes AsyncStream
- `GameState` - Immutable value with all game info
- `GameAction` - Player actions
- `GameEvent` - What happened
- `ActionRejection` - Error with context
- `PlayerView` - Hidden-info projection

**No changes needed here.**

---

### iOS Adapter Layer (New)

```
iOS App/
├── Adapters/
│   ├── GameStateMapper.swift
│   │   Task: Convert GameState → ViewState (simpler for UI)
│   │   Responsibility:
│   │   - Extract player-visible info
│   │   - Format for display (card counts not details)
│   │   - Calculate derived UI state
│   │
│   ├── ActionDispatcher.swift
│   │   Task: Send player actions to GameStore
│   │   Responsibility:
│   │   - Serialize action from UI
│   │   - Handle ActionRejection
│   │   - Retry logic (optional)
│   │
│   └── ErrorPresenter.swift
│       Task: Convert ActionRejection → user-facing message
│       Responsibility:
│       - Localize error text
│       - Categorize errors (warning vs. fatal)
│       - Suggest recovery
```

### App Layer (ViewModels)

```
iOS App/
├── Game/
│   ├── GameCoordinator.swift
│   │   Task: Orchestrate game setup → gameplay → winner
│   │   Owns: GameStore, game lifecycle
│   │
│   ├── GameViewModel.swift
│   │   Task: Adapt GameStore for SwiftUI
│   │   - Current GameState (via @Published)
│   │   - Legal actions list
│   │   - Current player info
│   │   - Error state
│   │
│   ├── MarketplaceViewModel.swift
│   │   Task: Format marketplace for display
│   │   - 6 card slots with count/color info
│   │   - Demand levels
│   │
│   ├── PlayerHandViewModel.swift
│   │   Task: Format hand for display
│   │   - Card count per color
│   │   - Is hand limit reached?
│   │
│   ├── FleetViewModel.swift
│   │   Task: Format player ships
│   │   - Ships with cube info
│   │   - Cube counts per color
│   │
│   └── GameSettingsViewModel.swift
│       Task: Configuration before game start
│       - Player count
│       - End-game rule
│       - Rules options
```

### Views Layer (SwiftUI)

```
iOS App/
└── Views/
    ├── GameBoardView.swift
    │   - Main game board display
    │   - Layouts: marketplace, players, hands
    │
    ├── MarketplaceView.swift
    │   - 6 card slots
    │   - Card placement for delivery
    │
    ├── PlayerBoardView.swift
    │   - Fleet display
    │   - Special cards
    │   - Coin balance
    │
    ├── PlayerHandView.swift
    │   - Hand cards (counts, not details for other players)
    │   - Action to deliver
    │
    ├── ActionButtonsView.swift
    │   - Shows legal actions only
    │   - Dispatch to GameViewModel
    │
    ├── GameSetupView.swift
    │   - New game configuration
    │   - Player count, rules, first player
    │
    ├── GameEndView.swift
    │   - Winners and final standings
    │   - New game option
    │
    └── ErrorAlertView.swift
        - Displays ActionRejection as alert
        - Suggests legal alternatives
```

---

## Data Flow: One-Way

### Setup Phase
```
1. User taps "New Game"
2. GameSetupView → GameSettingsViewModel
3. Create GameConfiguration
4. GameCoordinator.startGame(config)
   → Instantiate GameStore
   → Subscribe to updates stream
   → Begin cube draft
5. GameViewModel updates with new state
6. GameBoardView renders
```

### Turn Phase
```
1. Player taps action (e.g., "Exchange")
2. ActionButtonsView calls GameViewModel.send(action)
3. GameViewModel.send()
   → ActionDispatcher.dispatch(action)
   → GameStore.send(action, by: player)
4. GameStore processes (pure function)
5. Publishes GameUpdate
6. GameViewModel receives via AsyncStream
7. Updates @Published var state
8. SwiftUI re-renders
```

### Error Handling
```
1. Invalid action submitted
2. GameStore throws ActionRejection
3. ActionDispatcher catches it
4. ErrorPresenter formats message
5. GameViewModel.errorState = formatted
6. ErrorAlertView displays
7. Player can retry with legal action
```

---

## Protocols & Abstractions

### GameViewModelDelegate
```swift
protocol GameViewModelDelegate: AnyObject {
    func gameDidEnd(winners: [PlayerID])
    func gameDidReject(error: ActionRejection)
}
```

### ActionDispatcher
```swift
protocol ActionDispatcher {
    func dispatch(_ action: GameAction, by player: PlayerID) throws(ActionRejection)
}
```

### ErrorPresenter
```swift
protocol ErrorPresenter {
    func present(_ rejection: ActionRejection) -> String
    func category(_ rejection: ActionRejection) -> ErrorCategory
}

enum ErrorCategory {
    case warning(String)
    case fatal(String)
    case suggestion([GameAction])
}
```

---

## Implementation Roadmap

### Step 1: GameCoordinator Setup
- [ ] Create GameCoordinator to manage GameStore lifecycle
- [ ] Handle initialization, loading, game end
- [ ] No SwiftUI knowledge

### Step 2: Adapters (Mapping Layer)
- [ ] GameStateMapper: GameState → ViewState
- [ ] ActionDispatcher: Send actions safely
- [ ] ErrorPresenter: ActionRejection → messages

### Step 3: Core ViewModels
- [ ] GameViewModel: main coordination
- [ ] MarketplaceViewModel: format cards
- [ ] PlayerHandViewModel: format hand

### Step 4: Basic SwiftUI Views
- [ ] GameBoardView (placeholder layout)
- [ ] MarketplaceView (6 slots)
- [ ] PlayerHandView (card colors)
- [ ] ActionButtonsView (legal actions)

### Step 5: Integration
- [ ] Wire ViewModels to Views
- [ ] Test action dispatch
- [ ] Test state updates
- [ ] Test error handling

### Step 6: Polish
- [ ] Game setup view
- [ ] Game end view
- [ ] Settings
- [ ] Error alerts

---

## Key Design Decisions

### Decision 1: Where Does GameStore Live?
**Option A:** GameCoordinator owns it (recommended)
- Pro: Lifecycle is clear, testable
- Con: Coordinator gets complex

**Option B:** Injected via Environment
- Pro: Multiple views access easily
- Con: Testing harder, implicit dependency

**Choose:** A - explicit ownership in Coordinator

### Decision 2: GameState Updates - Polling vs. Stream?
**Option A:** Polling (refresh on button tap)
- Pro: Simple
- Con: Stale state, bad UX

**Option B:** AsyncStream (async/await)
- Pro: Real-time, clean concurrency
- Con: Requires @MainActor compatibility

**Choose:** B - GameViewModel subscribes to GameStore.updates()

### Decision 3: Error Recovery - Automatic vs. Manual?
**Option A:** Automatically retry with sanitized action
- Pro: User-friendly
- Con: Hides problems

**Option B:** Show error, user must pick legal action
- Pro: Clear cause-effect
- Con: More taps

**Choose:** B - explicit, then suggest legal actions

### Decision 4: Hidden Information - Show All or Respect Rules?
**Option A:** Show all cards (cheat mode for testing)
- Pro: Easy debugging
- Con: Breaks game

**Option B:** Use PlayerView strictly
- Pro: Correct, fair
- Con: Can't see other hands

**Choose:** B - use PlayerView, but add debug toggle

---

## Code Examples

### GameCoordinator
```swift
actor GameCoordinator {
    private var gameStore: GameStore?
    private var currentConfig: GameConfiguration
    
    func startGame(_ config: GameConfiguration) {
        let state = try GameState.initial(config: config)
        gameStore = GameStore(initialState: state)
    }
    
    func send(_ action: GameAction, by player: PlayerID) throws(ActionRejection) {
        guard let store = gameStore else { throw ... }
        try await store.send(action, by: player)
    }
    
    func updates() -> AsyncStream<GameUpdate> {
        gameStore?.updates() ?? .empty
    }
}
```

### GameViewModel
```swift
@MainActor
class GameViewModel: ObservableObject {
    @Published var currentState: GameState?
    @Published var legalActions: [GameAction] = []
    @Published var error: ActionRejection?
    
    private let coordinator: GameCoordinator
    private var updateTask: Task<Void, Never>?
    
    func subscribeToUpdates() {
        updateTask = Task {
            for await update in await coordinator.updates() {
                currentState = update.newState
                legalActions = try? update.newState.legalActions(...)
            }
        }
    }
    
    func send(_ action: GameAction, by player: PlayerID) {
        Task {
            do {
                try await coordinator.send(action, by: player)
                error = nil
            } catch let rejection as ActionRejection {
                error = rejection
            }
        }
    }
}
```

### ActionButtonsView
```swift
struct ActionButtonsView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        VStack {
            ForEach(viewModel.legalActions, id: \.self) { action in
                Button(action: { viewModel.send(action) }) {
                    Text(action.description)
                }
            }
        }
    }
}
```

---

## Testing Strategy

### Unit Tests (by component)
```
- AdaptersTests/
  - GameStateMapperTests
  - ActionDispatcherTests
  - ErrorPresenterTests
- ViewModelsTests/
  - GameViewModelTests (mock GameStore)
  - CoordinatorTests
- ViewsTests/
  - GameBoardViewTests (preview snapshots)
```

### Integration Tests
```
- Coordinator + GameStore
- Full game flow via ViewModel
- State changes propagate to Views
- Error rejection updates UI
```

### UI Tests
```
- Tap actions in correct order
- Verify results on board
- Test error flows
```

---

## Performance Considerations

1. **GameViewModel.update()** runs on MainThread
   - Subscription to GameStore happens in async task
   - State updates are @Published (triggers SwiftUI)
   - Keep expensive computations in adapters

2. **GameStateMapper** does heavy lifting
   - Calculate derived UI state once per update
   - Memoize expensive calculations
   - Avoid recomputing in view body

3. **View Hierarchy**
   - Each view should be small and focused
   - Use @StateObject for sub-viewmodels
   - Consider `.environmentObject` for shared state

---

## Debug Features

### Add to GameViewModel for Testing
```swift
#if DEBUG
func showAllCards() { /* toggle PlayerView */ }
func instantWin() { /* force victory */ }
func skipToTurn(_ n: Int) { /* jump ahead */ }
#endif
```

### Logging
```swift
struct GameLogger {
    static func log(_ event: GameEvent) { print(event) }
    static func log(_ action: GameAction) { print(action) }
}
```

---

## Success Criteria

A clean iOS integration is achieved when:

1. ✅ Game package has ZERO SwiftUI/AppKit imports
2. ✅ ViewModels own GameStore, not views
3. ✅ All state flows unidirectionally (State → VM → View)
4. ✅ All actions flow unidirectionally (View → VM → GameStore)
5. ✅ Errors are handled without crashing
6. ✅ No @MainActor in game logic
7. ✅ Tests run without simulator
8. ✅ Code compiles with zero warnings

