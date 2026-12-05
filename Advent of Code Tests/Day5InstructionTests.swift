//
//  Day5InstructionTests.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-05.
//  SPDX-License-Identifier: MIT
//

import Testing
@testable import AdventOfCode

struct Day5InstructionTests {

    @Test("Append")
    func append() {
        #expect(Day5.Instruction.append(3).apply(to: 0) == 3)
        #expect(Day5.Instruction.append(3).apply(to: 3) == 33)
    }

    @Test("Multiply")
    func multiply() {
        #expect(Day5.Instruction.multiply(11).apply(to: 0) == 0)
        #expect(Day5.Instruction.multiply(11).apply(to: 123) == 1353)
    }

    @Test("Divide")
    func divide() {
        #expect(Day5.Instruction.divide(7).apply(to: 118) == 16)
        #expect(Day5.Instruction.divide(7).apply(to: 16) == 2)

    }

    @Test("Replace")
    func replace() {
        #expect(Day5.Instruction.replace("1", "8").apply(to: 101) == 808)
        #expect(Day5.Instruction.replace("0", "8").apply(to: 0) == 8)

    }

    @Test("Octal")
    func octal() {
        #expect(Day5.Instruction.octal.apply(to: 123) == 173)
        #expect(Day5.Instruction.octal.apply(to: 173) == 255)

    }

    @Test("Backspace")
    func backspace() {
        #expect(Day5.Instruction.backspace.apply(to: 26) == 2)
        #expect(Day5.Instruction.backspace.apply(to: 2) == 0)
    }
}
