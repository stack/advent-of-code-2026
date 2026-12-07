//
//  Day07.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-07.
//  SPDX-License-Identifier: MIT
//

import Accelerate
import Foundation

public struct Day7: AdventDay {

    enum Rule {
        case known(String, Point)
        case offset(String, Point, String)
        case between(String, String, String)
    }

    public var data: String

    public var benchmark: Bool = true

    public init(data: String) {
        self.data = data
    }

    public func part1() async throws -> Any {
        try solve(for: "SHOVEL")
    }

    public func part2() async throws -> Any {
        try solve(for: "X")
    }

    private func solve(for targetLabel: String) throws -> Point {
        let rules = try parseRules(lines: lines)

        var labelSet: Set<String> = []

        for rule in rules {
            switch rule {
            case .between(let key, let lhs, let rhs):
                labelSet.insert(key)
                labelSet.insert(lhs)
                labelSet.insert(rhs)
            case .offset(let key, _, let other):
                labelSet.insert(key)
                labelSet.insert(other)
            case .known(let key, _):
                labelSet.insert(key)
            }
        }

        var labels = Array(labelSet).sorted()

        guard let targetIndex = labels.firstIndex(of: targetLabel) else {
            throw AdventOfCodeError.runError("Failed to find label \(targetLabel)")
        }

        labels.remove(at: targetIndex)
        labels.insert(targetLabel, at: 0)

        var equations: [[Int?]] = []
        var answers: [Point] = []

        for rule in rules {
            var equation = [Int?](repeating: nil, count: labels.count)
            var answer: Point = .zero

            switch rule {
            case .between(let key, let lhs, let rhs):
                let keyIndex = labels.firstIndex(of: key)!
                let lhsIndex = labels.firstIndex(of: lhs)!
                let rhsIndex = labels.firstIndex(of: rhs)!

                equation[keyIndex] = 2
                equation[lhsIndex] = -1
                equation[rhsIndex] = -1
            case .offset(let key, let offset, let other):
                let keyIndex = labels.firstIndex(of: key)!
                let otherIndex = labels.firstIndex(of: other)!

                equation[keyIndex] = 1
                equation[otherIndex] = -1

                answer = offset
            case .known(let key, let point):
                let keyIndex = labels.firstIndex(of: key)!

                equation[keyIndex] = 1
                answer = point
            }

            equations.append(equation)
            answers.append(answer)
        }

        var matrixValues: [Double] = []
        var rowIndices: [Int32] = []
        var columnStarts: [Int] = []

        for column in (0 ..< labels.count) {
            columnStarts.append(Int(rowIndices.count))

            for row in (0 ..< rules.count) {
                guard let value = equations[row][column] else { continue }

                matrixValues.append(Double(value))
                matrixValues.append(0.0)

                rowIndices.append(Int32(row))
            }
        }

        columnStarts.append(Int(rowIndices.count))

        var bValues: [Double] = []

        let vectorLength = max(labels.count, rules.count)

        for answer in answers {
            bValues.append(Double(answer.x))
            bValues.append(Double(answer.y))
        }

        var xValues = [Double](repeating: 0.0, count: vectorLength * 2)

        columnStarts.withUnsafeMutableBufferPointer { columnStartsPointer in
            rowIndices.withUnsafeMutableBufferPointer { rowIndicesPointer in
                matrixValues.withUnsafeMutableBufferPointer { valuesPointer in
                    bValues.withUnsafeMutableBufferPointer { bValuesPointer in
                        xValues.withUnsafeMutableBufferPointer { xValuesPointer in
                            let structure = SparseMatrixStructureComplex(
                                rowCount: Int32(rules.count),
                                columnCount: Int32(labels.count),
                                columnStarts: columnStartsPointer.baseAddress!,
                                rowIndices: rowIndicesPointer.baseAddress!,
                                attributes: SparseAttributesComplex_t(),
                                blockSize: 1
                            )

                            let a = SparseMatrix_Complex_Double(structure: structure, data: OpaquePointer(valuesPointer.baseAddress!))
                            let llt = SparseFactor(SparseFactorizationQR, a)

                            let b = DenseVector_Complex_Double(count: Int32(answers.count), data: OpaquePointer(bValuesPointer.baseAddress!))
                            let x = DenseVector_Complex_Double(count: Int32(vectorLength), data: OpaquePointer(xValuesPointer.baseAddress!))

                            SparseSolve(llt, b, x)
                        }
                    }
                }
            }
        }

        let point = Point(x: Int(round(xValues[0])), y: Int(round(xValues[1])))
        return point
    }

    private func parseRules(lines: [String]) throws -> [Rule] {
        let knownRegex = /(.+) is at (\d+),(\d+)/
        let offsetRegex = /(.+) is ([+-]\d+),([+-]\d+) from (.+)/
        let betweenRegex = /(.+) is between (.+) and (.+)/

        return try lines.map { line in
            if let match = line.firstMatch(of: knownRegex), let x = Int(match.output.2), let y = Int(match.output.3) {
                let key = String(match.output.1)
                let point = Point(x: x, y: y)

                return .known(key, point)
            } else if let match = line.firstMatch(of: offsetRegex), let x = Int(match.output.2), let y = Int(match.output.3) {
                let key = String(match.output.1)
                let point = Point(x: x, y: y)
                let other = String(match.output.4)

                return .offset(key, point, other)
            } else if let match = line.firstMatch(of: betweenRegex) {
                let key = String(match.output.1)
                let lhs = String(match.output.2)
                let rhs = String(match.output.3)

                return .between(key, lhs, rhs)
            } else {
                throw AdventOfCodeError.parseError("Failed to parse line: \(line)")
            }

        }
    }
}
