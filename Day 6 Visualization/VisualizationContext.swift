//
//  VisualizationContext.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-06.
//  SPDX-License-Identifier: MIT
//

import AdventOfCode
import Foundation
import QuartzCore
import Visualization

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

final class VisualizationContext: Solution2DContext {

    private let lines: [String]

    override var name: String {
        "Day 6"
    }

    override init(width: Int, height: Int, frameRate: Double) {
        guard let bundle = Bundle(identifier: "us.gerstacker.advent-of-code.2026") else {
            fatalError("Failed to find bundle for 'us.gerstacker.advent-of-code.2026'.")
        }

        guard let dataURL = bundle.url(forResource: "Day06", withExtension: "txt") else {
            fatalError("Couldn't find file 'Day06.txt' in the 'Resources' directory.")
        }

        let data = try! String(contentsOf: dataURL, encoding: .utf8)
        lines = data.components(separatedBy: "\n")

        super.init(width: width, height: height, frameRate: frameRate)
    }

    @concurrent
    override func run() async throws {
        var grid = Day6.Grid()

        var actions: [(Day6.Grid.Action, [[Int]])] = []
        try grid.parse(lines: lines) { action, data in
            actions.append((action, data))
        }

        for action in actions {
            try await draw { context in
                renderGrid(data: action.1, in: context)

                switch action.0 {
                case .add(let value, let point):
                    break
                case .swap(let lhs, let lhsPoint, let rhs, let rhsPoint):
                    break
                @unknown default:
                    break
                }
            }
        }
    }

    nonisolated private func renderGrid(data: [[Int]], in context: CGContext) {
        let size = data.count

        let screenWidth = CGFloat(context.width)
        let screenHeight = CGFloat(context.height)

        let blockWidth = screenWidth / CGFloat(size)
        let blockHeight = screenHeight / CGFloat(size)
        let blockSize = floor(min(blockWidth, blockHeight))

        let xOffset = (screenWidth - (blockSize * CGFloat(size))) / 2.0
        let yOffset = (screenHeight - (blockSize * CGFloat(size))) / 2.0

        let blockBorder = CGColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1.0)
        let valueText = NativeColor.black.cgColor

        let font = NativeFont.systemFont(ofSize: blockSize * 0.35)

        let backgroundRect = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        fill(rect: backgroundRect, color: NativeColor.white.cgColor, in: context)

        for (y, row) in data.enumerated() {
            for (x, value) in row.enumerated() {
                let rect = CGRect(x: xOffset + CGFloat(x) * blockSize , y: yOffset + CGFloat(y) * blockSize, width: blockSize, height: blockSize)
                stroke(rect: rect, color: blockBorder, in: context)

                if value != -1 {
                    draw(text: String(value), color: valueText, font: font, rect: rect, in: context)
                }
            }
        }
    }
}
