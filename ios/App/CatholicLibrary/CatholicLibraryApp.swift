//
//  CatholicLibraryApp.swift
//  Catholic Library
//

import SwiftUI
import LumenDesign

@main
struct CatholicLibraryApp: App {
    init() {
        FontRegistrar.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .dynamicTypeSize(...DynamicTypeSize.appMaximum)
                .pageGround()
                .preferredColorScheme(.dark)
                .tint(AppColors.gold)
        }
    }
}
