//
//  bookreserveApp.swift
//  bookreserve
//
//  Created by aminekasdaoui on 16/6/2026.
//

import SwiftUI

struct RootView: View {
    @State private var splashDone = false

    var body: some View {
        if splashDone {
            ContentView()
        } else {
            AnimatedSplashScreen()
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation(.easeOut(duration: 0.4)) {
                            splashDone = true
                        }
                    }
                }
        }
    }
}

@main
struct bookreserveApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
