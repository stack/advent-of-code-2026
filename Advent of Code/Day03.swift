//
//  Day03.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-03.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day3: AdventDay {

    struct Forest {
        var trees: Set<Point> = []
        var maxX: Int = 0
        var maxY: Int = 0

        mutating func addTree(at point: Point) {
            trees.insert(point)
            maxX = max(maxX, point.x)
            maxY = max(maxY, point.y)
        }

        func hasSquare(from topLeft: Point, to bottomRight: Point) -> Bool {
            guard trees.contains(topLeft) else { return false }
            guard trees.contains(bottomRight) else { return false }

            let topRight = Point(x: bottomRight.x, y: topLeft.y)
            guard trees.contains(topRight) else { return false }

            let bottomLeft = Point(x: topLeft.x, y: bottomRight.y)
            guard trees.contains(bottomLeft) else { return false }

            return true
        }

        func hasRotatedSquare(from topLeft: Point, to topRight: Point) -> Bool {
            guard trees.contains(topLeft) else { return false }
            guard trees.contains(topRight) else { return false }

            let deltaX = topRight.x - topLeft.x
            let deltaY = topRight.y - topLeft.y

            let bottomRight = Point(x: topRight.x - deltaY, y: topRight.y + deltaX)
            guard trees.contains(bottomRight) else { return false }

            let bottomLeft = Point(x: topLeft.x - deltaY, y: topLeft.y + deltaX)
            guard trees.contains(bottomLeft) else { return false }

            return true
        }

        func totalSquares() -> Int {
            var totalSquares = 0

            for tree in trees {
                var nextPoint = Point(x: tree.x + 1, y: tree.y + 1)

                while nextPoint.x <= maxX, nextPoint.y <= maxY {
                    if hasSquare(from: tree, to: nextPoint) {
                        totalSquares += 1
                    }

                    nextPoint.x += 1
                    nextPoint.y += 1
                }
            }

            return totalSquares
        }

        func totalRotatedSquares() -> Int {
            var totalSquares = 0

            for tree in trees where tree.x < maxX && tree.y < maxY {
                for x in (tree.x + 1 ... maxX) {
                    for y in (tree.y + 1 ... maxY) {
                        let otherTree = Point(x: x, y: y)

                        if hasRotatedSquare(from: tree, to: otherTree) {
                            totalSquares += 1
                        }
                    }
                }
            }

            return totalSquares
        }
    }

    public var data: String

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        let forest = parseTrees()

        return forest.totalSquares()
    }

    public func part2() async throws -> Any {
        let forest = parseTrees()

        return forest.totalSquares() + forest.totalRotatedSquares()
    }

    private func parseTrees() -> Forest {
        var forest = Forest()

        for (y, row) in lines.enumerated() {
            for (x, value) in row.enumerated() {
                guard value == "#" else { continue }

                forest.addTree(at: Point(x: x, y: y))
            }
        }

        return forest
    }
}
