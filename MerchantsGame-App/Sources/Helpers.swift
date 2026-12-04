// Helper: Coordinator for screen transitions and game flow
// Will be integrated once agents complete their screens

import SwiftUI
import MerchantsGame

// MARK: - Routing & Navigation
enum GamePhaseRoute {
    case setup
    case draft
    case playing
    case gameOver
}

// MARK: - Action Handling Helpers
extension GameAction {
    var description: String {
        switch self {
        case .passPlanning:
            return "Pass (Skip Planning)"
        case .endPlanning:
            return "End Planning"
        case .exchangeCube(let ship, _, let good):
            return "Exchange Cube on Ship \(ship) for \(goodName(good))"
        case .buySpecialCard(let kind, _):
            return "Buy \(kind.description)"
        case .deliverCards:
            return "Deliver Cards"
        case .drawCards:
            return "Draw 2 Cards"
        case .skipTrading:
            return "Skip Trading Phase"
        case .draftCube(let good, _):
            return "Draft \(goodName(good)) Cube"
        }
    }
}

func goodName(_ good: GoodType) -> String {
    switch good {
    case .sugar: return "Sugar"
    case .indigo: return "Indigo"
    case .spices: return "Spices"
    case .tea: return "Tea"
    case .silk: return "Silk"
    case .lumber: return "Lumber"
    }
}

extension SpecialCardKind {
    var description: String {
        switch self {
        case .ship:
            return "Ship"
        case .largeShip:
            return "Large Ship"
        case .office:
            return "Office"
        case .crane:
            return "Crane"
        case .tradeAgreement:
            return "Trade Agreement"
        case .customsHouse:
            return "Customs House"
        }
    }
}

// GoodType.description and other properties are defined in MerchantsGame package

extension GoodType {
    var color: Color {
        switch self {
        case .sugar: return .white
        case .indigo: return .blue
        case .spices: return .red
        case .tea: return .green
        case .silk: return .purple
        case .lumber: return .brown
        }
    }
}

// MARK: - Screen Factory (Once all screens are built)
// This will be called from ContentView to show the right screen based on gamePhase
// Placeholder until all agents finish building screens
struct ScreenFactory {
    static func buildScreen(_ phase: String, viewModel: GameViewModel) -> AnyView {
        // Will be populated once screens are built
        // For now: placeholder
        return AnyView(Text("Loading... \(phase)"))
    }
}
