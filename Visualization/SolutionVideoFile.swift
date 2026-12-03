//
//  SolutionVideoFile.swift
//  Advent of Code 2026 Visualization
//
//  Created by Stephen H. Gerstacker on 2023-11-26.
//  SPDX-License-Identifier: MIT
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

@Observable
final class SolutionVideoFile: WritableDocument {

    static let writableContentTypes: [UTType] = [.mpeg4Movie]

    private let sourceURL: URL

    init(sourceURL: URL) {
        self.sourceURL = sourceURL
    }

    func writer(configuration: sending WriteConfiguration) -> sending FileWrapperDocumentWriter<URL> {
        FileWrapperDocumentWriter(configuration) { snapshot, _ in
            try FileWrapper(url: snapshot)
        }
    }

    @MainActor
    func snapshot(contentType: UTType) async throws -> sending URL {
        sourceURL
    }
}
