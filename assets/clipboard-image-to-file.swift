#!/usr/bin/swift

import AppKit
import Foundation

func writePNG(_ data: Data, to path: String) throws {
    try data.write(to: URL(fileURLWithPath: path), options: .atomic)
}

func imageFromPasteboard(_ pb: NSPasteboard) -> NSImage? {
    if let image = NSImage(pasteboard: pb) {
        return image
    }

    if let urlString = pb.string(forType: .fileURL),
       let url = URL(string: urlString),
       let image = NSImage(contentsOf: url) {
        return image
    }

    return nil
}

guard CommandLine.arguments.count == 2 else {
    fputs("usage: clipboard-image-to-file.swift /path/to/output.png\n", stderr)
    exit(64)
}

let outputPath = CommandLine.arguments[1]
let pasteboard = NSPasteboard.general

if let pngData = pasteboard.data(forType: .png) {
    do {
        try writePNG(pngData, to: outputPath)
        exit(0)
    } catch {
        fputs("failed to write png data: \(error)\n", stderr)
        exit(1)
    }
}

guard let image = imageFromPasteboard(pasteboard),
      let tiffData = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiffData),
      let pngData = bitmap.representation(using: .png, properties: [:]) else {
    exit(10)
}

do {
    try writePNG(pngData, to: outputPath)
    exit(0)
} catch {
    fputs("failed to write converted png data: \(error)\n", stderr)
    exit(1)
}
