//
//  Day06.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-06.
//  SPDX-License-Identifier: MIT
//

internal import Algorithms
import Foundation

public struct Day6: AdventDay {

    public var data: String

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        var grid = Grid()
        try grid.parse(lines: lines)

        return grid.center
    }

    public func part2() async throws -> Any {
        var grid = Grid()
        try grid.parse(lines: lines)

        let targetPoint1 = useSampleData ? Point(x: 11, y: 20) : Point(x: 47, y: 30)
        let targetPoint2 = useSampleData ? Point(x: 10, y: 22) : Point(x: 29, y: 59)
        let targetPoint3 = useSampleData ? Point(x: 12, y: 20) : Point(x: 56, y: 35)

        let targetDeltas = [
            targetPoint1 &- targetPoint2,
            targetPoint1 &- targetPoint3,
            targetPoint2 &- targetPoint3
        ]

        for _ in (0 ..< 4) { // Rotations
            if grid.check(targetDeltas: targetDeltas) { break }

            grid.flipX()
            if grid.check(targetDeltas: targetDeltas) { break }

            grid.flipY()
            if grid.check(targetDeltas: targetDeltas) { break }

            grid.flipX()
            if grid.check(targetDeltas: targetDeltas) { break }

            grid.flipY()
            if grid.check(targetDeltas: targetDeltas) { break }

            grid.rotate()
        }

        guard grid.check(targetDeltas: targetDeltas) else {
            throw AdventOfCodeError.runError("No solution found!")
        }

        grid.printGrid()

        let targetValue = useSampleData ? 7 : 2026

        guard let targetPoint = grid.coordinate(of: targetValue), let firstPoint = grid.coordinate(of: 1) else {
            throw AdventOfCodeError.runError("Failed to find target value")
        }

        let finalDelta = targetPoint1 &- firstPoint
        let finalPoint = targetPoint &+ finalDelta

        return finalPoint
    }

    public struct Grid {

        public nonisolated enum Action: Sendable {
            case add(Int,Point)
            case swap(Int,Point,Int, Point)
        }

        public private(set) var data: [[Int]] = []
        public private(set) var size: Int = 0

        private var onAction: ((Action, [[Int]]) -> Void)? = nil

        var center: Int {
            data[size / 2][size / 2]
        }

        public init() { }

        func check(targetDeltas: [Point]) -> Bool {
            guard let point1 = coordinate(of: 1) else { return false }
            guard let point2 = coordinate(of: 2) else { return false }
            guard let point3 = coordinate(of: 3) else { return false }

            let deltas = [
                point1 &- point2,
                point1 &- point3,
                point2 &- point3,
            ]

            return deltas == targetDeltas
        }

        func coordinate(of value: Int) -> Point? {
            for (y, row) in data.enumerated() {
                for (x, data) in row.enumerated() {
                    if data == value {
                        return Point(x: x, y: y)
                    }
                }
            }

            return nil
        }

        mutating func flipX() {
            for row in (0 ..< size) {
                for lhs in (0 ..< size / 2) {
                    let rhs = (size - 1) - lhs

                    let temp = data[row][lhs]
                    data[row][lhs] = data[row][rhs]
                    data[row][rhs] = temp

                    onAction?(.swap(data[row][rhs], Point(x: lhs, y: row), data[row][lhs], Point(x: rhs, y: row)), data)
                }
            }
        }

        mutating func flipY() {
            for column in (0 ..< size) {
                for lhs in (0 ..< size / 2) {
                    let rhs = (size - 1) - lhs

                    let temp = data[lhs][column]
                    data[lhs][column] = data[rhs][column]
                    data[rhs][column] = temp

                    onAction?(.swap(data[rhs][column], Point(x: column, y: lhs), data[lhs][column], Point(x: column, y: rhs)), data)
                }
            }
        }

        mutating func rotate() {
            flipX()

            for x in (0 ..< size) {
                guard x < size - 1 else { continue }
                for y in (x + 1 ..< size) {
                    let temp = data[x][y]
                    data[x][y] = data[y][x]
                    data[y][x] = temp

                    onAction?(.swap(data[y][x], Point(x: x, y: y), data[x][y], Point(x: y, y: x)), data)
                }
            }
        }

        public mutating func parse(lines: [String], onAction: ((Action, [[Int]]) -> Void)? = nil) throws {
            let connections = try buildConnections(lines: lines)

            size = Int(sqrt(Double(connections.keys.count)))
            data = [[Int]](repeating: [Int](repeating: -1, count: size), count: size)
            self.onAction = onAction

            try fillGrid(connections: connections)
        }

        func printGrid() {
            for row in data {
                print(row)
            }

            print()
        }

        private func buildConnections(lines: [String]) throws -> [Int:Set<Int>] {
            var connections: [Int:Set<Int>] = [:]

            for line in lines {
                let parts = line.components(separatedBy: "-")
                guard parts.count == 2 else { throw AdventOfCodeError.parseError("Failed to parse line: \(line)") }

                guard let lhs = Int(parts[0]) else { throw AdventOfCodeError.parseError("LHS was not a number: \(parts[0])") }

                let neighborStrings = parts[1].components(separatedBy: ",")
                let neighbors = neighborStrings.compactMap { Int($0) }
                guard neighbors.count == neighborStrings.count else { throw AdventOfCodeError.parseError("Neighbors conversion failed: \(parts[1])") }

                connections[lhs, default: []].formUnion(neighbors)

                for neighbor in neighbors {
                    connections[neighbor, default: []].insert(lhs)
                }
            }

            return connections
        }

        private mutating func fillGrid(connections: [Int:Set<Int>]) throws {
            var corners = connections.filter { $0.value.count == 2 }.map { $0.key }.sorted()
            guard corners.count == 4 else { throw AdventOfCodeError.runError("Failed to find 4 corners") }

            let edges = connections.filter { $0.value.count == 3 }.map { $0.key }

            print("Corners: \(corners)")
            print("Edges: \(edges)")
            print("Size: \(size)")

            let topLeft = corners.removeFirst()

            var topRight: Int?
            var topRightPath: [Int]?

            var bottomLeft: Int?
            var bottomLeftPath: [Int]?

            for corner in corners {
                if let path = path(from: topLeft, to: corner, edges: edges, size: size, connections: connections) {
                    if topRight == nil {
                        topRight = corner
                        topRightPath = path
                    } else {
                        bottomLeft = corner
                        bottomLeftPath = path
                    }
                }
            }

            guard let topRight, let topRightPath else { throw AdventOfCodeError.runError("Could not find top-right") }
            guard let bottomLeft, let bottomLeftPath else { throw AdventOfCodeError.runError("Could not find bottom-left") }

            print("Top-Left: \(topLeft)")
            print("Top-Right: \(topRight) -> \(topRightPath)")
            print("Bottom-Left: \(bottomLeft) -> \(bottomLeftPath)")

            for (index, value) in topRightPath.enumerated() {
                data[0][index] = value
                onAction?(.add(value, Point(x: index, y: 0)), data)
            }

            for (index, value) in bottomLeftPath.enumerated() {
                data[index][0] = value
                onAction?(.add(value, Point(x: 0, y: index)), data)
            }

            for row in (0 ..< size) {
                for column in (0 ..< size) {
                    guard data[row][column] == -1 else { continue }

                    let above = data[row-1][column]
                    let left = data[row][column-1]
                    let diag = data[row-1][column-1]

                    guard let aboveNeighbors = connections[above] else { throw AdventOfCodeError.runError("No above neighbors for \(column), \(row)" ) }
                    guard let leftNeighbors = connections[left] else { throw AdventOfCodeError.runError("No left neighbors for \(column), \(row)") }

                    var common = aboveNeighbors.intersection(leftNeighbors)
                    common.remove(diag)

                    guard common.count == 1, let value = common.first else { throw AdventOfCodeError.runError("Could not determine value for \(column), \(row)") }

                    data[row][column] = value
                    onAction?(.add(value, Point(x: column, y: row)), data)
                }
            }
        }

        private func path(from: Int, to: Int, edges: [Int], size: Int, connections: [Int:Set<Int>]) -> [Int]? {
            let solver = AStarSolver<Int> { current, neighbor, _ in
                if neighbor == to {
                    return 1
                } else if edges.contains(neighbor) {
                    return 1
                } else {
                    return .max
                }
            } neighbors: { key in
                Array(connections[key, default: []])
            }

            return try? solver.solve(start: from, target: to)
        }
    }
}
