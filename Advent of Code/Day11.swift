//
//  Day11.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-11.
//  SPDX-License-Identifier: MIT
//

internal import Algorithms
import Foundation

public struct Day11: AdventDay {

    public var data: String

    public init(data: String) {
        self.data = data.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func part1() async throws -> Any {
        var acc: Int64 = 2026

        for line in lines {
            print("Running [\(acc)]: \(line)")

            let parts = line.components(separatedBy: " ")

            if parts.count == 9 {
                guard let ifValue = Int64(parts[8]) else { throw AdventOfCodeError.parseError("If value didn't parse: \(parts[8])") }

                switch parts[7] {
                case "<":
                    if acc >= ifValue {
                        print("- Skipping: \(acc) < \(ifValue)")
                        continue
                    }
                case ">":
                    if acc <= ifValue {
                        print("- Skipping: \(acc) > \(ifValue)")
                        continue
                    }
                default:
                    throw AdventOfCodeError.parseError("Unhandled if condition: \(parts[1])")
                }
            }

            switch parts[3] {
            case "+":
                guard let value = Int64(parts[4]) else { throw AdventOfCodeError.parseError("Add value could not be parsed: \(parts[4])") }
                print("- Next: \(acc) + \(value) = \(acc + value)")
                acc += value
            case "-":
                guard let value = Int64(parts[2]) else { throw AdventOfCodeError.parseError("Minus value could not be parsed: \(parts[2])") }
                print("- Next: \(value) - \(acc) = \(value - acc)")
                acc = value - acc
            default:
                throw AdventOfCodeError.parseError("Unhandled operation: \(parts[3])")
            }
        }

        return acc
    }

    enum Condition {
        case none
        case lessThan(Int64)
        case greaterThan(Int64)
    }

    enum Instruction {
        case add(Int64, Condition)
        case minus(Int64, Condition)

        var condition: Condition {
            switch self {
            case .add(_, let condition): condition
            case .minus(_, let condition): condition
            }
        }
    }

    func parse(lines: [String]) throws -> [Instruction] {
        try lines.map { line in
            let parts = line.components(separatedBy: " ")

            let condition: Condition

            if parts.count == 9 {
                guard let ifValue = Int64(parts[8]) else { throw AdventOfCodeError.parseError("If value didn't parse: \(parts[8])") }

                switch parts[7] {
                case "<":
                    condition = .lessThan(ifValue)
                case ">":
                    condition = .greaterThan(ifValue)
                default:
                    throw AdventOfCodeError.parseError("Unhandled if condition: \(parts[1])")
                }
            } else {
                condition = .none
            }

            switch parts[3] {
            case "+":
                guard let value = Int64(parts[4]) else { throw AdventOfCodeError.parseError("Add value could not be parsed: \(parts[4])") }
                return Instruction.add(value, condition)
            case "-":
                guard let value = Int64(parts[2]) else { throw AdventOfCodeError.parseError("Minus value could not be parsed: \(parts[2])") }
                return Instruction.minus(value, condition)
            default:
                throw AdventOfCodeError.parseError("Unhandled operation: \(parts[3])")
            }
        }
    }

    public func part2() async throws -> Any {
        var intersections = [Intersection(lowerBound: .min, upperBound: .max, count: 1)]

        for instruction in try parse(lines: lines) {
            var countChanges: [Int64:Int] = [:]

            let record: (Intersection) -> Void = { intersection in
                guard intersection.lowerBound <= intersection.upperBound else { return }

                countChanges[intersection.lowerBound, default: 0] += intersection.count

                if intersection.upperBound != .max {
                    countChanges[intersection.upperBound + 1, default: 0] -= intersection.count
                }
            }

            for intersection in intersections {
                let nextIntersection: Intersection

                switch instruction.condition {
                case .lessThan(let conditionValue):
                    let other = Intersection(lowerBound: conditionValue, upperBound: .max, count: 1)
                    record(intersection.intersect(intersection.intersect(other)))

                    guard conditionValue != .min else { continue }

                    let nextOther = Intersection(lowerBound: .min, upperBound: conditionValue - 1, count: 1)
                    nextIntersection = intersection.intersect(nextOther)
                case .greaterThan(let conditionValue):
                    let other = Intersection(lowerBound: .min, upperBound: conditionValue, count: 1)
                    record(intersection.intersect(other))

                    guard conditionValue != .max else { continue }

                    let nextOther = Intersection(lowerBound: conditionValue + 1, upperBound: .max, count: 1)
                    nextIntersection = intersection.intersect(nextOther)
                default:
                    nextIntersection = intersection
                }

                let newIntersection: Intersection

                switch instruction {
                case .add(let value, _):
                    newIntersection = nextIntersection + value
                case .minus(let value, _):
                    newIntersection = value - nextIntersection
                }

                record(newIntersection)
            }

            intersections.removeAll()

            var count = 0
            var start = Int64.min

            for position in countChanges.keys.sorted() {
                guard let delta = countChanges[position], delta != 0 else { continue }

                if count != 0 && start < position {
                    let intersection = Intersection(lowerBound: start, upperBound: position - 1, count: count)
                    intersections.append(intersection)
                }

                count += delta
                start = position
            }

            if count > 0 {
                let intersection = Intersection(lowerBound: start, upperBound: .max, count: count)
                intersections.append(intersection)
            }
        }

        for intersection in intersections {
            if intersection.lowerBound <= 2026 && 2026 <= intersection.upperBound {
                return intersection.count
            }
        }

        return 0
    }
}

struct Intersection {

    var lowerBound: Int64
    var upperBound: Int64
    var count: Int

    func intersect(_ other: Intersection) -> Intersection {
        let lb = max(lowerBound, other.lowerBound)
        let ub = min(upperBound, other.upperBound)

        return Intersection(lowerBound: lb, upperBound: ub, count: count)
    }
}

func + (lhs: Intersection, rhs: Int64) -> Intersection {
    let otherLB = rhs < 0 ? Int64.min - rhs : Int64.min
    let otherUB = rhs > 0 ? Int64.max - rhs : Int64.max
    let other = Intersection(lowerBound: otherLB, upperBound: otherUB, count: 1)
    let clipped = lhs.intersect(other)

    if clipped.lowerBound > clipped.upperBound {
        return clipped
    } else {
        return Intersection(lowerBound: clipped.lowerBound + rhs, upperBound: clipped.upperBound + rhs, count: lhs.count)
    }
}

func - (lhs: Intersection, rhs: Int64) -> Intersection {
    let otherLB = rhs > 0 ? Int64.min + rhs : Int64.min
    let otherUB = rhs < 0 ? Int64.max + rhs : Int64.max
    let other = Intersection(lowerBound: otherLB, upperBound: otherUB, count: 1)
    let clipped = lhs.intersect(other)

    if clipped.lowerBound > clipped.upperBound {
        return clipped
    } else {
        return Intersection(lowerBound: clipped.lowerBound - rhs, upperBound: clipped.upperBound - rhs, count: lhs.count)
    }
}

func - (lhs: Int64, rhs: Intersection) -> Intersection {
    let otherLB = lhs >= 0 ? lhs - Int64.max : Int64.min
    let otherUB = lhs < 0 ? lhs - Int64.min : Int64.max
    let other = Intersection(lowerBound: otherLB, upperBound: otherUB, count: 1)
    let clipped = rhs.intersect(other)

    if clipped.lowerBound > clipped.upperBound {
        return clipped
    } else {
        return Intersection(lowerBound: lhs - clipped.upperBound, upperBound: lhs - clipped.lowerBound, count: clipped.count)
    }
}
