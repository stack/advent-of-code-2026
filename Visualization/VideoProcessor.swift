//
//  VideoProcessor.swift
//  Advent of Code 2026
//
//  Created by Stephen H. Gerstacker on 2026-12-03.
//  SPDX-License-Identifier: MIT
//

import AVFoundation
import Foundation

final class VideoProcessor {

    private let width: Int
    private let height: Int
    private let frameRate: Double
    private let frameTimeStep: CMTime
    private var currentFrameTime: CMTime = .zero

    private var writer: AVAssetWriter? = nil
    private var writerInput: AVAssetWriterInput? = nil
    private var receiver: AVAssetWriterInput.PixelBufferReceiver? = nil

    private var lastPixelBuffer: CVReadOnlyPixelBuffer? = nil

    init(width: Int, height: Int, frameRate: Double) {
        precondition(width % 2 == 0)
        precondition(height % 2 == 0)

        self.width = width
        self.height = height
        self.frameRate = frameRate

        frameTimeStep = CMTime(seconds: 1.0 / frameRate, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
    }

    func prepare(url: URL) throws {
        // Remove the previous recording if it exists
        if FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) {
            try FileManager.default.removeItem(at: url)
        }

        // Build the asset writer and its inputs
        let writer = try AVAssetWriter(url: url, fileType: .mp4)

        let videoSettings: [String:Any] = [
            AVVideoCodecKey: AVVideoCodecType.hevc,
            AVVideoWidthKey: NSNumber(value: width),
            AVVideoHeightKey: NSNumber(value: height)
        ]

        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)

        let attributes = CVPixelBufferCreationAttributes(
            pixelFormatType: CVPixelFormatType(rawValue: kCVPixelFormatType_32BGRA),
            size: CVImageSize(width: width, height: height),
            compatibility: .metalTexture
        )

        let receiver = writer.inputPixelBufferReceiver(for: writerInput, pixelBufferAttributes: attributes)

        try writer.start()
        writer.startSession(atSourceTime: currentFrameTime)

        self.writer = writer
        self.writerInput = writerInput
        self.receiver = receiver
    }

    func draw(in drawingCallback: (CGContext) -> Void) async throws -> CVReadOnlyPixelBuffer {
        guard let receiver else { throw SolutionError.apiError("Video processor receiver is missing") }
        guard let pool = receiver.pixelBufferPool else { throw SolutionError.apiError("No pixel buffer pool available") }

        var pixelBuffer = try pool.makeMutablePixelBuffer()

        try pixelBuffer.accessUnsafeMutableRawPlaneBytes { planes in
            guard let plane = planes.first else { throw SolutionError.apiError("Failed to get first pixel buffer plane") }
            guard let data = plane.bytes.baseAddress else { throw SolutionError.apiError("Failed to get first plane bytes") }

            guard let context = CGContext(
                data: data,
                width: plane.properties.size.width,
                height: plane.properties.size.height,
                bitsPerComponent: 8,
                bytesPerRow: plane.properties.bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue + CGBitmapInfo.byteOrder32Little.rawValue
            ) else {
                throw SolutionError.apiError("Failed to create context for drawing")
            }

            context.setAllowsFontSmoothing(true)
            context.setShouldSmoothFonts(true)

            drawingCallback(context)
        }

        let readOnlyPixelBuffer = CVReadOnlyPixelBuffer(pixelBuffer)
        self.lastPixelBuffer = readOnlyPixelBuffer

        try await receiver.append(readOnlyPixelBuffer, with: currentFrameTime)
        currentFrameTime = CMTimeAdd(currentFrameTime, frameTimeStep)

        return readOnlyPixelBuffer
    }

    func repeatLastFrame() async throws {
        guard let receiver else { return }
        guard let lastPixelBuffer else { return }

        try await receiver.append(lastPixelBuffer, with: currentFrameTime)
        currentFrameTime = CMTimeAdd(currentFrameTime, frameTimeStep)
    }

    func complete() async {
        receiver?.finish()
        writerInput?.markAsFinished()
        await writer?.finishWriting()
    }
}
