//
//  Day04.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-04.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day4: AdventDay {

    enum Instruction: CustomDebugStringConvertible {
        case r
        case o
        case y
        case g
        case b
        case v
        case unknown

        static var known: [Instruction] { [.r, .o, .y, .g, .b, .v]}

        static func parse(line: String) -> [Instruction] {
            line.map { char in
                switch char {
                case "r": .r
                case "o": .o
                case "y": .y
                case "g": .g
                case "b": .b
                case "v": .v
                case "?": .unknown
                default: fatalError("Unknown instruction: \(char)")
                }
            }
        }

        var debugDescription: String {
            switch self {
            case .r: "r"
            case .o: "o"
            case .y: "y"
            case .g: "g"
            case .b: "b"
            case .v: "v"
            case .unknown: "?"
            }
        }
    }

    public var data: String
    public var useSampleData: Bool = true

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        let allInstructions = lines.map(Instruction.parse(line:))
        var total = 0

        for instructions in allInstructions where !instructions.isEmpty {
            guard let count = run(instructions: instructions) else {
                throw AdventOfCodeError.runError("Couldn't find a count for \(instructions)")
            }

            total += count
        }

        return total
    }

    public func part2() async throws -> Any {
        let allInstructions = lines.map(Instruction.parse(line:))
        let instructions = allInstructions.reduce(into: []) { $0.append(contentsOf: $1) }

        guard let count = run(instructions: instructions) else {
            throw AdventOfCodeError.runError("Couldn't find a count for \(instructions)")
        }

        return count
    }

    func expand(instructions: [Instruction]) -> [[Instruction]] {
        var result: [[Instruction]] = []

        var queue: [[Instruction]] = [instructions]

        while !queue.isEmpty {
            let current = queue.removeFirst()

            guard let replaceIndex = current.firstIndex(of: .unknown) else {
                result.append(current)
                continue
            }

            var next = current

            for value in Instruction.known {
                next[replaceIndex] = value
                queue.append(next)
            }
        }

        return result
    }

    func match(instructions: [Instruction], barcode: [Instruction]) -> Bool {
        for (index, barcodeValue) in barcode.enumerated() {
            guard barcodeValue != .unknown else { continue }

            let instructionIndex = index % instructions.count
            let instructionValue = instructions[instructionIndex]

            guard barcodeValue == instructionValue else { return false }

        }

        return true
    }

    func run(instructions: [Instruction]) -> Int? {
        print("Barcode: \(instructions)")

        for prefix in (1 ... instructions.count) {
            let start = Array(instructions.prefix(prefix))
            print("- Start: \(start)")
            let attempts = expand(instructions: start)

            for attempt in attempts {
                print("- Attempt: \(attempt)")

                if match(instructions: attempt, barcode: instructions) {
                    print("MATCH!")
                    return attempt.count
                }
            }
        }

        return nil
    }
}
