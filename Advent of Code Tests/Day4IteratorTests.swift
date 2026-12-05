//
//  Day4IteratorTests.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-04.
//  SPDX-License-Identifier: MIT
//

import Testing
@testable import AdventOfCode

struct Day4IteratorTests {

    @Test("Iterator Generates Properly")
    func iteratorGeneration() throws {
        var iterator = Day4.InstructionIterator([.unknown, .unknown])

        var results: [[Day4.Instruction]] = []

        while let result = iterator.next() {
            results.append(result)
        }

        try #require(results.count == 36)
        #expect(results[0] == [.r, .r])
        #expect(results[1] == [.o, .r])
        #expect(results[2] == [.y, .r])
        #expect(results[3] == [.g, .r])
        #expect(results[4] == [.b, .r])
        #expect(results[5] == [.v, .r])
        #expect(results[6] == [.r, .o])
        #expect(results[7] == [.o, .o])
        #expect(results[8] == [.y, .o])
        #expect(results[9] == [.g, .o])
        #expect(results[10] == [.b, .o])
        #expect(results[11] == [.v, .o])
        #expect(results[12] == [.r, .y])
        #expect(results[13] == [.o, .y])
        #expect(results[14] == [.y, .y])
        #expect(results[15] == [.g, .y])
        #expect(results[16] == [.b, .y])
        #expect(results[17] == [.v, .y])
        #expect(results[18] == [.r, .g])
        #expect(results[19] == [.o, .g])
        #expect(results[20] == [.y, .g])
        #expect(results[21] == [.g, .g])
        #expect(results[22] == [.b, .g])
        #expect(results[23] == [.v, .g])
        #expect(results[24] == [.r, .b])
        #expect(results[25] == [.o, .b])
        #expect(results[26] == [.y, .b])
        #expect(results[27] == [.g, .b])
        #expect(results[28] == [.b, .b])
        #expect(results[29] == [.v, .b])
        #expect(results[30] == [.r, .v])
        #expect(results[31] == [.o, .v])
        #expect(results[32] == [.y, .v])
        #expect(results[33] == [.g, .v])
        #expect(results[34] == [.b, .v])
        #expect(results[35] == [.v, .v])
    }
}
