//
//  Day08.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-08.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day8: AdventDay {

    public var data: String

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        let (seed, start, length) = try parse(lines: lines)
        return solve(seed: seed, start: start, length: length)
    }

    public func part2() async throws -> Any {
        let (seed, start, length) = try parse(lines: lines)
        return solve(seed: seed, start: start + 100_000_000_000_000, length: length)
    }

    private func solve(seed: String, start: Int64, length: Int64) -> String {
        let letters = Array(seed)
        let seedCount = Int64(letters.count)
        var password = ""

        for position in (start ..< start + length) {
            var currentPosition = position

            while currentPosition > seedCount {
                let inside = Double(1 + 8 * currentPosition - 8 * seedCount)
                let n = ceil((-1 + sqrt(inside)) / 2)
                let tn = n * (n + 1) / 2
                let length = Int64(tn) + seedCount
                let offset = length - currentPosition + 1
                currentPosition = Int64(n) + offset - 1
            }

            password += String(letters[Int(currentPosition - 1)])
        }

        return password
    }

    private func parse(lines: [String]) throws -> (String, Int64, Int64) {
        var seed: String = ""
        var start: Int64 = 0
        var length: Int64 = 0

        for line in lines {
            let parts = line.components(separatedBy: ": ")
            guard parts.count == 2 else { throw AdventOfCodeError.parseError("Failed to split line: \(line)") }

            switch parts[0] {
            case "Seed":
                seed = parts[1]
            case "Password start":
                guard let value = Int64(parts[1]) else { throw AdventOfCodeError.parseError("Failed to get start: \(line)") }
                start = value
            case "Password length":
                guard let value = Int64(parts[1]) else { throw AdventOfCodeError.parseError("Failed to get length: \(line)") }
                length = value
            default:
                throw AdventOfCodeError.parseError("Unhandled data: \(line)")
            }
        }

        return (seed, start, length)
    }

}
