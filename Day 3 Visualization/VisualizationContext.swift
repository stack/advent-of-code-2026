//
//  VisualizationContext.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-03.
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

    private let treeWidth: CGFloat
    private let treeHeight: CGFloat
    private let offsetX: CGFloat
    private let offsetY: CGFloat

    private let forest: Day3.Forest

    private nonisolated struct Square: Comparable, Sendable {
        var topLeft: Point
        var topRight: Point
        var bottomRight: Point
        var bottomLeft: Point

        static func <(lhs: Self, rhs: Self) -> Bool {
            if lhs.topLeft.y == rhs.topLeft.y {
                return lhs.topLeft.x < rhs.topLeft.x
            } else {
                return lhs.topLeft.y < rhs.topLeft.y
            }

        }
    }

    override var name: String {
        "Day 3"
    }

    override init(width: Int, height: Int, frameRate: Double) {
        guard let bundle = Bundle(identifier: "us.gerstacker.advent-of-code.2026") else {
            fatalError("Failed to find bundle for 'us.gerstacker.advent-of-code.2026'.")
        }

        guard let dataURL = bundle.url(forResource: "Day03", withExtension: "txt") else {
            fatalError("Couldn't find file 'Day03.txt' in the 'Resources' directory.")
        }

        let data = try! String(contentsOf: dataURL, encoding: .utf8)

        var forest = Day3.Forest()
        forest.parse(data: data)

        treeWidth = floor(CGFloat(width) / CGFloat(forest.maxX + 1))
        treeHeight = floor(CGFloat(height) / CGFloat(forest.maxY + 1))

        offsetX = (CGFloat(width) - (treeWidth * CGFloat(forest.maxX + 1))) / 2.0
        offsetY = (CGFloat(height) - (treeHeight * CGFloat(forest.maxY + 1))) / 2.0

        self.forest = forest

        super.init(width: width, height: height, frameRate: frameRate)
    }

    @concurrent
    override func run() async throws {
        // Get the squares
        var squares: [Square] = []

        _ = forest.totalSquares { topLeft, topRight, bottomRight, bottomLeft in
            squares.append(Square(topLeft: topLeft, topRight: topRight, bottomRight: bottomRight, bottomLeft: bottomLeft))
        }

        _ = forest.totalRotatedSquares { topLeft, topRight, bottomRight, bottomLeft in
            squares.append(Square(topLeft: topLeft, topRight: topRight, bottomRight: bottomRight, bottomLeft: bottomLeft))
        }

        squares.sort()

        // Render!
        try await draw { context in
            render(forest: forest, visitedTrees: [], in: context)
        }

        for _ in (0 ..< 60) {
            try await repeatLastFrame()
        }

        var visitedTrees: Set<Point> = []
        var lastSquare: Square? = nil

        for square in squares {
            if let lastSquare {
                for step in (1 ..< 5) {
                    try await draw { context in
                        render(forest: forest, visitedTrees: visitedTrees, in: context)
                        render(previous: lastSquare, next: square, delta: CGFloat(step) / CGFloat(5), in: context)
                    }
                }
            }

            visitedTrees.insert(square.topLeft)
            visitedTrees.insert(square.topRight)
            visitedTrees.insert(square.bottomRight)
            visitedTrees.insert(square.bottomLeft)

            try await draw { context in
                render(forest: forest, visitedTrees: visitedTrees, in: context)
                render(square: square, in: context)
            }

            lastSquare = square
        }
    }

    nonisolated private func render(previous: Square, next: Square, delta: CGFloat, in context: CGContext) {
        let lineColor = NativeColor.systemRed.cgColor

        let topLeft = SIMD2<Float>(previous.topLeft) + (SIMD2<Float>(next.topLeft) - SIMD2<Float>(previous.topLeft)) * Float(delta)
        let topRight = SIMD2<Float>(previous.topRight) + (SIMD2<Float>(next.topRight) - SIMD2<Float>(previous.topRight)) * Float(delta)
        let bottomRight = SIMD2<Float>(previous.bottomRight) + (SIMD2<Float>(next.bottomRight) - SIMD2<Float>(previous.bottomRight)) * Float(delta)
        let bottomLeft = SIMD2<Float>(previous.bottomLeft) + (SIMD2<Float>(next.bottomLeft) - SIMD2<Float>(previous.bottomLeft)) * Float(delta)

        var points = [topLeft, topRight, bottomRight, bottomLeft].map { tree in
            let x = offsetX + (treeWidth * CGFloat(tree.x)) + (treeWidth / 2.0)
            let y = offsetY + (treeHeight * CGFloat(tree.y)) + (treeHeight / 2.0)

            return CGPoint(x: x, y: y)
        }

        let firstPoint = points.removeFirst()
        context.move(to: firstPoint)

        for point in points {
            context.addLine(to: point)
        }

        context.closePath()

        context.setStrokeColor(lineColor)
        context.setLineWidth(5.0)
        context.strokePath()
    }

    nonisolated private func render(square: Square, in context: CGContext) {
        let lineColor = NativeColor.systemRed.cgColor

        var points = [square.topLeft, square.topRight, square.bottomRight, square.bottomLeft].map { tree in
            let x = offsetX + (treeWidth * CGFloat(tree.x)) + (treeWidth / 2.0)
            let y = offsetY + (treeHeight * CGFloat(tree.y)) + (treeHeight / 2.0)

            return CGPoint(x: x, y: y)
        }

        let firstPoint = points.removeFirst()
        context.move(to: firstPoint)

        for point in points {
            context.addLine(to: point)
        }

        context.closePath()

        context.setStrokeColor(lineColor)
        context.setLineWidth(5.0)
        context.strokePath()
    }

    nonisolated private func render(forest: Day3.Forest, visitedTrees: Set<Point>, in context: CGContext) {
        let backgroundRect = CGRect(x: 0, y: 0, width: width, height: height)
        fill(rect: backgroundRect, color: NativeColor.white.cgColor, in: context)

        let fontSize = floor(treeHeight)
        let font = NativeFont.systemFont(ofSize: fontSize)

        for tree in forest.trees {
            let text = visitedTrees.contains(tree) ? "🎄" : "🌲"

            let x = offsetX + (CGFloat(tree.x) * treeWidth)
            let y = offsetY + (CGFloat(tree.y) * treeHeight)
            let rect = CGRect(x: x, y: y, width: treeWidth, height: treeHeight)

            draw(text: text, color: NativeColor.black.cgColor, font: font, rect: rect, in: context)
        }
    }
}
