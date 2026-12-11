//
//  Day10.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-10.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day10: AdventDay {

    public nonisolated struct Region: Sendable {

        public nonisolated enum Tile: Sendable {
            case crystal
            case path
        }

        var tiles: [Point:Tile] = [:]
        var width: Int = 0
        var height: Int = 0
        var robots: [Point] = []
        var shelters: [Point] = []

        mutating func parse(line: String) throws {
            for (x, value) in line.enumerated() {
                let point = Point(x: x, y: height)

                switch value {
                case "#": tiles[point] = .crystal
                case ".": tiles[point] = .path
                case "@":
                    robots.append(point)
                    tiles[point] = .path
                case "S":
                    shelters.append(point)
                    tiles[point] = .path
                default: throw AdventOfCodeError.parseError("Unhandled value: \(value)")
                }

                width = max(width, x)
            }

            height += 1
        }

        func solve() async throws -> Int {
            try await withThrowingTaskGroup { group in
                for (robot, shelter) in zip(robots, shelters) {
                    group.addTask {
                        let solver = AStarSolver<Point> { current, neighbor, costSoFar in
                            (costSoFar ?? 0) + 1
                        } heuristic: { current, next in
                            Int(next.distance(to: shelter))
                        } neighbors: { current in
                            current.cardinalNeighbors.filter { tiles[$0] == .path }
                        }

                        let path = try solver.solve(start: robot, target: shelter)

                        return path.count - 1
                    }

                }

                var count = 0

                for try await result in group {
                    count += result
                }

                return count
            }
        }

        func broadcastSolve() async throws -> Int {
            var cache: [Point:Int] = [:]

            let solver = AStarSolver<[Point]> { current, neighbor, costSoFar in
                (costSoFar ?? 0) + 1
            } heuristic: { current, next in
                var heuristic: Int = 0

                for (nextIndex, nextValue) in next.enumerated() {
                    if let cached = cache[nextValue] {
                        heuristic = max(heuristic, cached)
                    } else {
                        let shelter = shelters[nextIndex]

                        let solver = AStarSolver<Point> { current, neighbor, costSoFar in
                            (costSoFar ?? 0) + 1
                        } heuristic: { current, next in
                            Int(next.distance(to: shelter))
                        } neighbors: { current in
                            current.cardinalNeighbors.filter { tiles[$0] == .path }
                        }

                        let path = try! solver.solve(start: nextValue, target: shelter)

                        cache[nextValue] = path.count

                        heuristic = max(heuristic, path.count)
                    }
                }

                return heuristic
            } neighbors: { current in
                var neighbors: [[Point]] = []

                let ups = current.map { c in
                    let next = c.up
                    return tiles[next] == .path ? next : c
                }

                neighbors.append(ups)

                let downs = current.map { c in
                    let next = c.down
                    return tiles[next] == .path ? next : c
                }

                neighbors.append(downs)

                let lefts = current.map { c in
                    let next = c.left
                    return tiles[next] == .path ? next : c
                }

                neighbors.append(lefts)

                let rights = current.map { c in
                    let next = c.right
                    return tiles[next] == .path ? next : c
                }

                neighbors.append(rights)

                return neighbors

            }

            let path = try solver.solve(start: robots, target: shelters)

            return path.count - 1
        }
    }

    public var data: String

    public init(data: String) {
        self.data = data.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func part1() async throws -> Any {
        let regions = try parse(lines: lines)

        return try await withThrowingTaskGroup { group in
            for region in regions {
                group.addTask { try await region.solve() }
            }

            var count = 1

            for try await result in group {
                count *= result
            }

            return count
        }
    }

    public func part2() async throws -> Any {
        let regions = try parse(lines: lines)

        return try await withThrowingTaskGroup { group in
            for region in regions {
                group.addTask { try await region.broadcastSolve() }
            }

            var count = 1

            for try await result in group {
                count *= result
            }

            return count
        }
    }

    public func parse(lines: [String]) throws -> [Region] {
        var regions: [Region] = []
        var current = Region()

        for line in lines {
            guard !line.isEmpty else {
                regions.append(current)
                current = Region()

                continue
            }

            try current.parse(line: line)
        }

        regions.append(current)

        return regions
    }
}
