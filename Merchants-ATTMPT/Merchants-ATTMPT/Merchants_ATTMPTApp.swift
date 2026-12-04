//
//  Merchants_ATTMPTApp.swift
//  Merchants-ATTMPT
//
//  Created by AD on 04/12/2026.
//

import SwiftUI
import MerchantsGame_App

@main
struct Merchants_ATTMPTApp: App {
    @StateObject private var viewModel = GameViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
