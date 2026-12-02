//
//  Day02.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-01.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day2: AdventDay {

    public var data: String

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        var lastDistance = 0

        for line in lines {
            let instructions = try parse(line: line)

            var currentPosition = 0
            var totalDistance = 0

            for instruction in instructions {
                let distance = distance(from: currentPosition, to: instruction)

                totalDistance += distance
                currentPosition = instruction
            }

            print("\(line) -> \(totalDistance)")
            lastDistance = totalDistance
        }

        return lastDistance
    }

    public func part2() async throws -> Any {
        var lastDistance = 0

        for line in lines {
            let instructions = try parse(line: line)

            var instructionCounts = [Int](repeating: 0, count: 6)
            var totalInstructions = 0

            for instruction in instructions {
                instructionCounts[instruction] += 1
                totalInstructions += 1
            }

            var currentPosition = 0
            var totalDistance = 0

            while totalInstructions > 0 {
                for nextPosition in (1 ... 6).reversed() {
                    let index = (currentPosition + nextPosition) % instructionCounts.count

                    guard instructionCounts[index] != 0 else { continue }

                    totalDistance += nextPosition
                    currentPosition = index

                    instructionCounts[index] -= 1
                    totalInstructions -= 1

                    break
                }
            }

            print("\(line) -> \(totalDistance)")
            lastDistance = totalDistance
        }

        return lastDistance
    }

    private func distance(from: Int, to: Int) -> Int {
        let delta = to - from
        return delta <= 0 ? delta + 6 : delta
    }

    private func parse(line: String) throws -> [Int] {
        try line.map { char in
            switch char {
            case "r": 0
            case "o": 1
            case "y": 2
            case "g": 3
            case "b": 4
            case "v": 5
            default: throw AdventOfCodeError.runError("Invalid instruction: \(char)")
            }
        }
    }
}
