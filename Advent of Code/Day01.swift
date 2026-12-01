//
//  Day00.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-01.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day1: AdventDay {

    public var data: String

    public init(data: String) {
        self.data = data
    }

    struct Count {
        var id: Int
        var count: Int
    }

    public func part1() async throws -> Any {
        let counts = parse()
        let sorted = counts.sorted { $0.count > $1.count }

        guard sorted.count >= 3 else {
            throw AdventOfCodeError.runError("Did not find at least 3 counts")
        }


        return sorted[0].id * sorted[1].id * sorted[2].id
    }

    public func part2() async throws -> Any {
        let counts = parse()
        let sorted = counts.sorted { $0.count < $1.count }

        guard sorted.count >= 3 else {
            throw AdventOfCodeError.runError("Did not find at least 3 counts")
        }

        return sorted[0].id * sorted[1].id * sorted[2].id
    }

    private func parse() -> [Count] {
        var counts: [Int:Count] = [:]

        for line in lines {
            let id = Int(line)!

            if var existing = counts[id] {
                existing.count += 1
                counts[id] = existing
            } else {
                let count = Count(id: id, count: 1)
                counts[id] = count
            }
        }

        return Array(counts.values)
    }
}
