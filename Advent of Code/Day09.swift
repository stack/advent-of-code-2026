//
//  Day09.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-09.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day9: AdventDay {

    class Grid {

        var tiles: [[Tile]]
        var width: Int
        var height: Int
        var totalLength: Int

        var cost: Int {
            var totalCost = 0

            for (y, row) in tiles.enumerated() {
                for (x, value) in row.enumerated() {
                    let factor = 1 + y + (x * 1000)
                    totalCost += value.cost * factor
                }
            }

            return totalCost
        }

        init(tiles: [[Tile]]) {
            self.tiles = tiles

            width = tiles[0].count
            height = tiles.count

            totalLength = width * height

            for point in PointSequence(width: width, height: height) {
                totalLength -= tiles[point.y][point.x].isObstruction ? 1 : 0
            }
        }

        func printGrid() {
            for row in tiles {
                print(row.map(\.debugDescription).joined())
            }
        }

        func attemptRepairs() {
            var didRepair = true

            while didRepair {
                didRepair = false

                let points = PointSequence(width: width, height: height)

                for point in points {
                    let tile = tiles[point.y][point.x]
                    guard tile == .damage else { continue }

                    if let newTile = resolveTile(at: point) {
                        tiles[point.y][point.x] = newTile
                        didRepair = true
                    }
                }
            }
        }

        func resolveRemaining() throws {
            guard resolve() else {
                throw AdventOfCodeError.runError("Failed to fill resolve")
            }
        }

        func resolve() -> Bool {
            var firstDamage: Point? = nil

            for point in PointSequence(width: width, height: height) {
                if tiles[point.y][point.x].isDamaged {
                    firstDamage = point
                    break
                }
            }

            guard let firstDamage else { return false }

            for tile in validTiles(at: firstDamage) {
                tiles[firstDamage.y][firstDamage.x] = tile

                let loopLength = loop(at: firstDamage)

                if loopLength == totalLength { return true }

                if loopLength == 0 {
                    if resolve() { return true }
                }

                tiles[firstDamage.y][firstDamage.x] = .damage
            }

            return false
        }

        func resolveTile(at point: Point) -> Tile? {
            let canUp = switch tile(at: point.up) {
            case .rightDown, .leftDown, .vertical: true
            default: false
            }

            let canDown = switch tile(at: point.down) {
            case .rightUp, .leftUp, .vertical: true
            default: false
            }

            let canLeft = switch tile(at: point.left) {
            case .rightUp, .rightDown, .horizontal: true
            default: false
            }

            let canRight = switch tile(at: point.right) {
            case .leftUp, .leftDown, .horizontal: true
            default: false
            }

            switch (canUp, canDown, canLeft, canRight) {
            case (true, true, false, false): return .vertical
            case (false, false, true, true): return .horizontal
            case (true, false, true, false): return .leftUp
            case (true, false, false, true): return .rightUp
            case (false, true, true, false): return .leftDown
            case (false, true, false, true): return .rightDown
            default: break
            }

            let possibleUp = switch tile(at: point.up) {
            case .damage, .rightDown, .leftDown, .vertical: true
            default: false
            }

            let possibleDown = switch tile(at: point.down) {
            case .damage, .rightUp, .leftUp, .vertical: true
            default: false
            }

            let possibleLeft = switch tile(at: point.left) {
            case .damage, .rightUp, .rightDown, .horizontal: true
            default: false
            }

            let possibleRight = switch tile(at: point.right) {
            case .damage, .leftUp, .leftDown, .horizontal: true
            default: false
            }

            return switch (possibleUp, possibleDown, possibleLeft, possibleRight) {
            case (true, true, false, false): .vertical
            case (false, false, true, true): .horizontal
            case (true, false, true, false): .leftUp
            case (true, false, false, true): .rightUp
            case (false, true, true, false): .leftDown
            case (false, true, false, true): .rightDown
            default: nil
            }
        }

        func tile(at point: Point) -> Tile? {
            guard point.x >= 0, point.y >= 0 else { return nil }
            guard point.x < width, point.y < height else { return nil }

            return tiles[point.y][point.x]
        }

        func loop(at point: Point) -> Int {
            var visited: Set<Point> = []
            var queue = [point]

            while !queue.isEmpty {
                let next = queue.removeFirst()
                let nextTile = tiles[next.y][next.x]

                guard let neighbors = nextTile.neighborDeltas else {
                    return 0
                }

                visited.insert(next)

                let lhs = next &+ neighbors.0
                let rhs = next &+ neighbors.1

                if !visited.contains(lhs) { queue.append(lhs) }
                if !visited.contains(rhs) { queue.append(rhs) }
            }

            return visited.count
        }

        func validTiles(at point: Point) -> [Tile] {
            let current = tiles[point.y][point.x]

            guard current.isDamaged else { return [] }

            let upTile = tile(at: point.up)
            let downTile = tile(at: point.down)
            let leftTile = tile(at: point.left)
            let rightTile = tile(at: point.right)

            let validTiles = Tile.traceTiles.filter { tile in
                if tile.pointsUp {
                    if let otherTile = upTile {
                        if otherTile.isObstruction { return false }
                        if otherTile.isTrace, !otherTile.pointsDown { return false }
                    } else {
                        return false
                    }
                }

                if tile.pointsDown {
                    if let otherTile = downTile {
                        if otherTile.isObstruction { return false }
                        if otherTile.isTrace, !otherTile.pointsUp { return false }
                    } else {
                        return false
                    }
                }

                if tile.pointsLeft {
                    if let otherTile = leftTile {
                        if otherTile.isObstruction { return false }
                        if otherTile.isTrace, !otherTile.pointsRight { return false }
                    } else {
                        return false
                    }
                }

                if tile.pointsRight {
                    if let otherTile = rightTile {
                        if otherTile.isObstruction { return false }
                        if otherTile.isTrace, !otherTile.pointsLeft { return false }
                    } else {
                        return false
                    }
                }

                if let upTile, upTile.isTrace, upTile.pointsDown, !tile.pointsUp { return false }
                if let downTile, downTile.isTrace, downTile.pointsUp, !tile.pointsDown { return false }
                if let leftTile, leftTile.isTrace, leftTile.pointsRight, !tile.pointsLeft { return false }
                if let rightTile, rightTile.isTrace, rightTile.pointsLeft, !tile.pointsRight { return false }

                return true
            }

            return validTiles
        }
    }

    public nonisolated enum Tile: CustomDebugStringConvertible, Sendable {
        case obstruction
        case damage
        case vertical
        case horizontal
        case rightDown
        case leftDown
        case rightUp
        case leftUp

        static let traceTiles: [Tile] = [.vertical, .horizontal, .rightDown, .leftDown, .rightUp, .leftUp]

        public static func from(_ value: Character) -> Self? {
            switch value {
            case "#": .obstruction
            case ".": .damage
            case "|": .vertical
            case "-": .horizontal
            case "F": .rightDown
            case "7": .leftDown
            case "L": .rightUp
            case "J": .leftUp
            default: nil
            }
        }

        public var cost: Int {
            switch self {
            case .obstruction: 0
            case .damage: 0
            case .vertical: 2
            case .horizontal: 3
            case .rightDown: 5
            case .leftDown: 7
            case .rightUp: 11
            case .leftUp: 13
            }
        }

        public var debugDescription: String {
            switch self {
            case .obstruction: "#"
            case .damage: "."
            case .vertical: "│"
            case .horizontal: "─"
            case .rightDown: "┌"
            case .leftDown: "┐"
            case .rightUp: "└"
            case .leftUp: "┘"
            }
        }

        public var neighborDeltas: (Point, Point)? {
            switch self {
            case .obstruction, .damage: nil
            case .vertical: (.zero.up, .zero.down)
            case .horizontal: (.zero.left, .zero.right)
            case .rightDown: (.zero.right, .zero.down)
            case .leftDown: (.zero.left, .zero.down)
            case .rightUp: (.zero.right, .zero.up)
            case .leftUp: (.zero.left, .zero.up)
            }
        }

        public var isTrace: Bool {
            switch self {
            case .obstruction, .damage: false
            default: true
            }
        }

        public var isObstruction: Bool {
            switch self {
            case .obstruction: true
            default: false
            }
        }

        public var isDamaged: Bool {
            switch self {
            case .damage: true
            default: false
            }
        }

        public var pointsUp: Bool {
            switch self {
            case .vertical, .leftUp, .rightUp: true
            default: false
            }
        }

        public var pointsDown: Bool {
            switch self {
            case .vertical, .leftDown, .rightDown: true
            default: false
            }
        }

        public var pointsLeft: Bool {
            switch self {
            case .horizontal, .leftUp, .leftDown: true
            default: false
            }
        }

        public var pointsRight: Bool {
            switch self {
            case .horizontal, .rightUp, .rightDown: true
            default: false
            }
        }
    }

    public var data: String

    public init(data: String) {
        self.data = data.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func part1() async throws -> Any {
        let grid = try parseGrid(lines: lines)
        grid.attemptRepairs()

        return grid.cost
    }

    public func part2() async throws -> Any {
        try await withCheckedThrowingContinuation { continuation in
            let thread = Thread {
                do {
                    let grid = try parseGrid(lines: lines)
                    grid.attemptRepairs()
                    try grid.resolveRemaining()

                    continuation.resume(returning: grid.cost)
                } catch {
                    continuation.resume(throwing: error)
                }
            }

            thread.stackSize *= 10

            thread.start()
        }
    }

    private func parseGrid(lines: [String]) throws -> Grid {
        let tiles = try lines.map { line in
            try line.map { value in
                guard let tile = Tile.from(value) else { throw AdventOfCodeError.parseError("Unrecognized tile: \(value)") }

                return tile
            }
        }

        let grid = Grid(tiles: tiles)

        return grid
    }
}
