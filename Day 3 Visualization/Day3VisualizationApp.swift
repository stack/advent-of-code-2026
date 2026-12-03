//
//  Day3VisualizationApp.swift
//  Day 3 Visualization
//
//  Created by Stephen H. Gerstacker on 2026-12-03.
//  SPDX-License-Identifier: MIT
//

import SwiftUI
import Visualization

@main
struct Day3VisualizationApp: App {

    @State var context: SolutionContext = VisualizationContext(width: 3840, height: 2160, frameRate: 60.0)

    var body: some Scene {

        WindowGroup {
#if os(macOS)
            SolutionView()
                .environment(context)
                .navigationTitle(context.name)
#else
            NavigationStack {
                SolutionView()
                    .environment(context)
                    .navigationTitle(context.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .ignoresSafeArea(.all, edges: [.bottom])
            }
#endif
        }
    }
}
