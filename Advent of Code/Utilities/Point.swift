//
//  Point.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2025-12-04.
//  SPDX-License-Identifier: MIT
//

import Foundation
import simd

public typealias Point = SIMD2<Int>

public extension Point {

    var cardinalNeighbors: [Point] {
        [
            Point(x: x - 1, y: y),
            Point(x: x , y: y - 1),
            Point(x: x + 1, y:  y),
            Point(x: x, y:  y + 1)
        ]
    }

    var neighbors: [Point] {
        [
            Point(x: x - 1, y: y),
            Point(x: x - 1, y: y - 1),
            Point(x: x, y: y - 1),
            Point(x: x + 1, y: y - 1),
            Point(x: x + 1, y: y),
            Point(x: x + 1, y: y + 1),
            Point(x: x, y:  y + 1),
            Point(x: x - 1, y: y + 1),
        ]
    }

    func distance(to other: Point) -> Double {
        let x2 = (x - other.x) * (x - other.x)
        let y2 = (y - other.y) * (y - other.y)

        return sqrt(Double(x2 + y2))
    }

    var up: Point { Point(x: x, y: y - 1) }
    var down: Point { Point(x: x, y: y + 1) }
    var left: Point { Point(x: x - 1, y: y) }
    var right: Point { Point(x: x + 1, y: y) }
}

public struct PointSequence: Sequence {

    public let width: Int
    public let height: Int

    public func makeIterator() -> PointSequenceIterator {
        PointSequenceIterator(width: width, height: height)
    }
}

public struct PointSequenceIterator: IteratorProtocol {

    public let width: Int
    public let height: Int

    private var current: Point = .zero

    public mutating func next() -> Point? {
        guard current.x < width, current.y < height else { return nil }

        var next = current
        next.x += 1

        if next.x >= width {
            next.x = 0
            next.y += 1
        }

        let value = current
        current = next

        return value
    }
}
