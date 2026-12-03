//
//  SolutionContext.swift
//  Advent of Code 2026 Visualization
//
//  Created by Stephen H. Gerstacker on 2023-11-26.
//  SPDX-License-Identifier: MIT
//

import AVFoundation
import Combine
import Foundation

@MainActor
@Observable
open class SolutionContext {

    // MARK: - Properties
    
    public var isPrepapred: Bool = false

    let renderer: SolutionRenderer
    let videoProcessor: VideoProcessor

    open var name: String {
        fatalError("Solution context name not set")
    }
    
    // MARK: - Initialization
    
    public init(width: Int, height: Int, frameRate: Double) {
        precondition(width % 2 == 0)
        precondition(height % 2 == 0)

        renderer = SolutionRenderer()
        videoProcessor = VideoProcessor(width: width, height: height, frameRate: frameRate)
    }
    
    public func prepare(url: URL) throws {
        try videoProcessor.prepare(url: url)
    }
    
    // MARK: - Drawing
    
    public func complete() async throws {
        await videoProcessor.complete()
    }
    
    // MARK: - Running

    @concurrent
    open func run() async throws {
        throw SolutionError.apiError("Subclasses must implement their own run method")
    }
}
