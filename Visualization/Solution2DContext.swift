//
//  Solution2DContext.swift
//  Advent of Code 2026 Visualization
//
//  Created by Stephen H. Gerstacker on 2023-11-26.
//  SPDX-License-Identifier: MIT
//

import AVFoundation
import Combine
import CoreText
import Foundation

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

open class Solution2DContext: SolutionContext {
    
    // MARK: - Properties

    nonisolated public let width: Int
    nonisolated public let height: Int

    nonisolated public let isDrawingFlipped: Bool
    nonisolated public let isTextFlipped: Bool

    public override init(width: Int, height: Int, frameRate: Double) {
        self.width = width
        self.height = height

        isDrawingFlipped = true
        isTextFlipped = true

        super.init(width: width, height: height, frameRate: frameRate)
    }

    // MARK: - Drawing

    public func draw(in drawingContext: (CGContext) -> Void) async throws {
        let pixelBuffer = try await videoProcessor.draw { context in
            context.saveGState()
            defer { context.restoreGState() }

            if isDrawingFlipped {
                context.translateBy(x: 0.0, y: CGFloat(height))
                context.scaleBy(x: 1.0, y: -1.0)
            }

            drawingContext(context)
        }

        renderer.setNextPixelBuffer(pixelBuffer)
    }

    public func repeatLastFrame() async throws {
        try await videoProcessor.repeatLastFrame()
    }
    
    // MARK: - Drawing Utilities
    
    nonisolated public func draw(text: String, color: CGColor, font: NativeFont, rect: CGRect, in context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }

        if isTextFlipped {
            context.translateBy(x: 0.0, y: CGFloat(height))
            context.scaleBy(x: 1.0, y: -1.0)
        }

        let textAttributed = NSAttributedString(string: text)
        
        let cfText = CFAttributedStringCreateMutableCopy(kCFAllocatorDefault, text.count, textAttributed)!
        let cfTextLength = CFAttributedStringGetLength(cfText)
        
        let textRange = CFRange(location: 0, length: cfTextLength)
        
        CFAttributedStringSetAttribute(cfText, textRange, kCTFontAttributeName, font)
        CFAttributedStringSetAttribute(cfText, textRange, kCTForegroundColorAttributeName, color)
        
        let maxSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        let frameSetter = CTFramesetterCreateWithAttributedString(cfText)
        let textSize = CTFramesetterSuggestFrameSizeWithConstraints(frameSetter, textRange, nil, maxSize, nil)

        let finalRect = if isTextFlipped {
            CGRect(x: rect.origin.x, y: CGFloat(context.height) - rect.origin.y - rect.size.height, width: rect.size.width, height: rect.size.height)
        } else {
            rect
        }

        let xOffset = (finalRect.width - textSize.width) / 2.0
        let yOffset = (finalRect.height - textSize.height) / 2.0
        
        let centeredFrame = finalRect.insetBy(dx: xOffset, dy: yOffset)
        
        let path = CGMutablePath()
        path.addRect(centeredFrame)
        
        let ctFrame = CTFramesetterCreateFrame(frameSetter, textRange, path, nil)
        
        CTFrameDraw(ctFrame, context)
    }
    
    nonisolated public func offscreenImage(draw: (CGContext) -> Void) -> CGImage? {
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0, space:
                CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue + CGBitmapInfo.byteOrder32Little.rawValue
        ) else {
            return nil
        }
        
        draw(context)
        
        return context.makeImage()
    }
    
    nonisolated public func fill(rect: CGRect, color: CGColor, in context: CGContext) {
        context.setFillColor(color)
        context.fill(rect)
    }
    
    nonisolated public func stroke(rect: CGRect, color: CGColor, in context: CGContext) {
        context.setStrokeColor(color)
        context.stroke(rect)
    }
}
