//
//  Day05.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-05.
//  SPDX-License-Identifier: MIT
//

internal import Algorithms
import Foundation

public struct Day5: AdventDay {

    struct CacheEntry: Hashable {
        var instruction: Instruction
        var value: Int
    }

    enum Instruction: Hashable {
        case append(Int)
        case multiply(Int)
        case divide(Int)
        case replace(String, String)
        case octal
        case backspace

        func apply(to value: Int) -> Int {
            switch self {
            case .append(let other):
                return (value * 10) + other
            case .multiply(let other):
                return value * other
            case .divide(let other):
                return value / other
            case .replace(let old, let new):
                let stringValue = String(value)
                let stringParts = stringValue.map { String($0) }
                let replacedParts = stringParts.map { $0 == old ? new : $0 }
                let replacedValue = replacedParts.joined()

                return Int(replacedValue)!
            case .octal:
                var quotient = value
                var nextValue = 0
                var multiplier = 1

                while quotient != 0 {
                    let newQuotient = quotient / 8
                    let remainder = quotient - (newQuotient * 8)

                    nextValue += remainder * multiplier
                    multiplier *= 10

                    quotient = newQuotient
                }

                return nextValue
            case .backspace:
                return value / 10
            }
        }
    }

    struct Workspace {

        var allInstructions: [Instruction]

        func keepPressing() -> Int {
            var cache: [CacheEntry:Int] = [:]

            for instruction in allInstructions {
                let entry = CacheEntry(instruction: instruction, value: 0)
                let value = instruction.apply(to: 0)
                cache[entry] = value
            }

            var hasAdded = true

            while hasAdded {
                hasAdded = false

                for instruction in allInstructions {
                    for value in cache.values {
                        let entry = CacheEntry(instruction: instruction, value: value)

                        guard cache[entry] == nil else { continue }

                        let nextValue = instruction.apply(to: value)

                        if nextValue >= 10_000 {
                            cache[entry] = value
                        } else {
                            cache[entry] = nextValue
                        }

                        hasAdded = true
                    }
                }
            }

            return Set(cache.values).reduce(0, +)
        }

        func pressAll(maxPresses: Int) -> Int {
            var values: Set<Int> = []

            var cache: [[Instruction]:Int] = [:]
            cache[[]] = 0

            var queue = allInstructions.map { [$0] }

            while !queue.isEmpty {
                let current = queue.removeFirst()
                let value = press(buttons: current, cache: &cache)
                values.insert(value)

                if current.count < maxPresses {
                    for instruction in allInstructions {
                        var next = current
                        next.append(instruction)
                        queue.append(next)
                    }
                }
            }

            return values.reduce(0, +)
        }

        private func press(buttons: [Instruction], cache: inout [[Instruction]:Int]) -> Int {
            precondition(!buttons.isEmpty)

            if let cached = cache[buttons] {
                return cached
            }

            let previous = Array(buttons.dropLast(1))

            if let cached = cache[previous], let last = buttons.last {
                let value = last.apply(to: cached)
                cache[buttons] = value

                return value
            }

            let value = buttons.reduce(0) { $1.apply(to: $0) }
            cache[buttons] = value

            return value
        }
    }

    public var data: String

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        let buttons = try parse(line: data)
        let workspace = Workspace(allInstructions: buttons)

        return workspace.pressAll(maxPresses: 3)
    }

    public func part2() async throws -> Any {
        let buttons = try parse(line: data)
        let workspace = Workspace(allInstructions: buttons)

        return workspace.keepPressing()
    }

    private func parse(line: String) throws -> [Instruction] {
        let buttons = line.components(separatedBy: " ")

        return try buttons.map { button in
            if let match = button.firstMatch(of: /\[(\d+)\]/), let value = Int(match.output.1) {
                Instruction.append(value)
            } else if let match = button.firstMatch(of: /\[\*(\d+)\]/), let value = Int(match.output.1) {
                Instruction.multiply(value)
            } else if let match = button.firstMatch(of: /\[\/(\d+)\]/), let value = Int(match.output.1) {
                Instruction.divide(value)
            } else if let match = button.firstMatch(of: /\[(\d+)->(\d+)]/) {
                Instruction.replace(String(match.output.1), String(match.output.2))
            } else if button == "[oct]" {
                Instruction.octal
            } else if button == "[bksp]" {
                Instruction.backspace
            } else {
                throw AdventOfCodeError.parseError("Invalid button: \(button)")
            }
        }
    }
}


