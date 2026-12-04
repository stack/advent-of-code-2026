//
//  Day04.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-04.
//  SPDX-License-Identifier: MIT
//

import Foundation

public struct Day4: AdventDay {

    actor InstructionVendor {
        var current: [Instruction]
        var final: [Instruction]
        let indexes: IndexSet

        var isDone = false

        init(_ instructions: [Instruction]) {
            self.current = instructions
            self.final = instructions

            var indexes = IndexSet()

            for (index, value) in instructions.enumerated() {
                guard value == .unknown else { continue }
                indexes.insert(index)

                current[index] = .r
                final[index] = .v
            }

            self.indexes = indexes
        }

        func next() -> [Instruction]? {
            // If we're done, return nothing
            guard !isDone else { return nil }

            // Store the previous, as this is what we'll return
            let previous = current

            // Swap at the indexes
            for index in indexes {
                let currentValue = current[index]
                let nextValue: Instruction = switch currentValue {
                case .r: .o
                case .o: .y
                case .y: .g
                case .g: .b
                case .b: .v
                case .v: .r
                case .unknown: fatalError("Found ? in a set of instructions")
                }

                current[index] = nextValue

                // If the swap went back to .r, we keep going to the next index
                guard nextValue == .r else {
                    break
                }
            }

            // We're done if we've hit the final
            isDone = previous == final

            return previous
        }

        func stop() {
            isDone = true
        }
    }

    struct InstructionIterator: IteratorProtocol {

        var current: [Instruction]
        var final: [Instruction]
        let indexes: IndexSet

        var isDone = false

        init(_ instructions: [Instruction]) {
            self.current = instructions
            self.final = instructions

            var indexes = IndexSet()

            for (index, value) in instructions.enumerated() {
                guard value == .unknown else { continue }
                indexes.insert(index)

                current[index] = .r
                final[index] = .v
            }

            self.indexes = indexes
        }

        mutating func next() -> [Instruction]? {
            // If we're done, return nothing
            guard !isDone else { return nil }

            // Store the previous, as this is what we'll return
            let previous = current

            // Swap at the indexes
            for index in indexes {
                let currentValue = current[index]
                let nextValue: Instruction = switch currentValue {
                case .r: .o
                case .o: .y
                case .y: .g
                case .g: .b
                case .b: .v
                case .v: .r
                case .unknown: fatalError("Found ? in a set of instructions")
                }

                current[index] = nextValue

                // If the swap went back to .r, we keep going to the next index
                guard nextValue == .r else {
                    break
                }
            }

            // We're done if we've hit the final
            isDone = previous == final

            return previous
        }
    }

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

        guard let count = runEx(instructions: instructions) else {
            throw AdventOfCodeError.runError("Couldn't find a count for \(instructions)")
        }

        return count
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

    func possible(instructions: [Instruction], barcode: [Instruction]) -> Bool {
        for (index, barcodeValue) in barcode.enumerated() {
            guard barcodeValue != .unknown else { continue }

            let instructionIndex = index % instructions.count
            let instructionValue = instructions[instructionIndex]

            guard instructionValue != .unknown else { continue }

            guard barcodeValue == instructionValue else { return false }
        }

        return true
    }

    func run(instructions: [Instruction]) -> Int? {
        print("Barcode: \(instructions)")

        for prefix in (1 ... instructions.count) {
            let start = Array(instructions.prefix(prefix))

            guard possible(instructions: start, barcode: instructions) else { continue }
            
            print("- Start: \(start)")

            var iterator = InstructionIterator(start)

            while let attempt = iterator.next() {
                print("- Attempt: \(attempt)")

                if match(instructions: attempt, barcode: instructions) {
                    print("MATCH!")
                    return attempt.count
                }
            }
        }

        return nil
    }

    func runEx(instructions: [Instruction]) -> Int? {
        print("Barcode: \(instructions)")

        for prefix in (1 ... instructions.count) {
            let start = Array(instructions.prefix(prefix))

            var queue: [[Instruction]] = [start]

            while !queue.isEmpty {
                let current = queue.removeFirst()

                if let index = current.firstIndex(of: .unknown) {
                    guard possible(instructions: current, barcode: instructions) else { continue }

                    print("- Possible swap at \(index): \(current)")

                    return current.count

                    // NOTE: We don't have to go further. We don't care about the exact answer
                    /*
                    for value in Instruction.known {
                        var next = current
                        next[index] = value

                        queue.append(next)
                    }
                     */
                } else {
                    if match(instructions: current, barcode: instructions) {
                        print("- MATCH: \(current)")
                        return current.count
                    }
                }
            }

        }

        return nil
    }

}
