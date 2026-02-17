import Foundation
import SwiftUI
import AppKit
import AVFoundation
import QuickLookThumbnailing
import UniformTypeIdentifiers

// Typealias to handle Sendable conformance for NSImage on macOS 13
private struct FileSelectionResult: @unchecked Sendable {
    let url: URL
    let thumbnail: NSImage?
}

enum FileType: String, CaseIterable, Identifiable {
    case video = "Video"
    case music = "Music"
    case picture = "Picture"
    case text = "Text"
    case pdf = "PDF"
    case all = "All"
    
    var id: String { rawValue }
    
    var extensions: [String] {
        switch self {
        case .video:
            return ["mp4", "mov", "mkv", "avi", "wmv", "flv", "m4v", "webm"]
        case .music:
            return ["mp3", "wav", "flac", "aac", "m4a", "ogg", "wma"]
        case .picture:
            return ["jpg", "jpeg", "png", "gif", "svg", "tiff", "tif", "raw", "bmp", "webp", "heic"]
        case .text:
            return ["txt", "md", "csv", "docx", "rtf", "doc", "odt"]
        case .pdf:
            return ["pdf"]
        case .all:
            return []
        }
    }
    
    var icon: String {
        switch self {
        case .video:
            return "film"
        case .music:
            return "music.note"
        case .picture:
            return "photo"
        case .text:
            return "doc.text"
        case .pdf:
            return "doc.richtext"
        case .all:
            return "folder"
        }
    }
}

enum FileSelectionError: LocalizedError {
    case noFolderSelected
    case invalidCount
    case folderNotAccessible(URL)
    case noFilesFound(FileType)
    case thumbnailGenerationFailed
    case copyFailed
    
    var errorDescription: String? {
        switch self {
        case .noFolderSelected:
            return "Please select a folder first."
        case .invalidCount:
            return "Please enter a valid number of files (1-10000)."
        case .folderNotAccessible(let url):
            return "Cannot access folder: \(url.lastPathComponent)"
        case .noFilesFound(let type):
            return "No \(type.rawValue.lowercased()) files found in the selected folder."
        case .thumbnailGenerationFailed:
            return "Failed to generate some thumbnails."
        case .copyFailed:
            return "Failed to copy file(s)."
        }
    }
}

@MainActor
class FileSelectionViewModel: ObservableObject {
    @Published var selectedFolder: URL?
    @Published var fileCount: Int = 5
    @Published var selectedFileType: FileType = .video
    @Published var selectedFiles: [FileItem] = []
    @Published var isScanning: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    @Published var isRecursive: Bool = true
    
    private let fileManager = FileManager.default
    
    init() {
        // No default folder - user must select one
    }
    
    private func setDefaultFolder() {
        selectedFolder = nil
    }
    
    func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "Select a folder to search for \(selectedFileType.rawValue.lowercased()) files"
        
        if let currentFolder = selectedFolder {
            panel.directoryURL = currentFolder
        }
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                if isAccessible(url: url) {
                    self.selectedFolder = url
                    self.errorMessage = nil
                } else {
                    errorMessage = FileSelectionError.folderNotAccessible(url).errorDescription
                    showError = true
                }
            }
        }
    }
    
    func isAccessible(url: URL) -> Bool {
        return fileManager.isReadableFile(atPath: url.path)
    }
    
    func resetToDefaults() {
        setDefaultFolder()
        fileCount = 5
        selectedFileType = .video
        selectedFiles = []
        errorMessage = nil
        showError = false
    }
    
    func runRandomSelection() {
        guard let folder = selectedFolder else {
            errorMessage = FileSelectionError.noFolderSelected.errorDescription
            showError = true
            return
        }
        
        guard isAccessible(url: folder) else {
            errorMessage = FileSelectionError.folderNotAccessible(folder).errorDescription
            showError = true
            return
        }
        
        let count = fileCount
        guard count > 0 && count <= 10000 else {
            errorMessage = FileSelectionError.invalidCount.errorDescription
            showError = true
            return
        }
        
        errorMessage = nil
        showError = false
        isScanning = true
        selectedFiles = []
        
        Task {
            print("Starting selection process for \(selectedFileType.rawValue) files...")
            
            do {
                let rawResults = try await performSelection(
                    folder: folder,
                    count: count,
                    fileType: selectedFileType,
                    recursive: isRecursive
                )
                
                print("Selection process finished. Found \(rawResults.count) files.")
                
                var finalFiles: [FileItem] = []
                for result in rawResults {
                    let fileItem = FileItem(
                        url: result.url,
                        fileType: selectedFileType,
                        thumbnail: result.thumbnail
                    )
                    finalFiles.append(fileItem)
                }
                
                self.selectedFiles = finalFiles
                self.isScanning = false
                
                if finalFiles.isEmpty {
                    self.errorMessage = FileSelectionError.noFilesFound(selectedFileType).errorDescription
                    self.showError = true
                }
            } catch {
                self.isScanning = false
                self.errorMessage = error.localizedDescription
                self.showError = true
            }
        }
    }
    
    @available(macOS, deprecated: 14.0, message: "NSImage Sendable conformance warning suppressed for macOS 13 compatibility")
    nonisolated private func performSelection(
        folder: URL,
        count: Int,
        fileType: FileType,
        recursive: Bool
    ) async throws -> [FileSelectionResult] {
        let extensions = fileType.extensions
        
        let allFiles = try await Task.detached(priority: .userInitiated) {
            var files: [URL] = []
            let fm = FileManager()
            let options: FileManager.DirectoryEnumerationOptions = [.skipsHiddenFiles]
            
            guard fm.fileExists(atPath: folder.path) else {
                throw FileSelectionError.folderNotAccessible(folder)
            }
            
            if recursive {
                if let enumerator = fm.enumerator(
                    at: folder,
                    includingPropertiesForKeys: [.isRegularFileKey, .isReadableKey],
                    options: options
                ) {
                    while let fileURL = enumerator.nextObject() as? URL {
                        autoreleasepool {
                            do {
                                let resourceValues = try fileURL.resourceValues(forKeys: [.isRegularFileKey, .isReadableKey])
                                guard resourceValues.isRegularFile == true else { return }
                                guard resourceValues.isReadable == true else { return }
                                
                                let pathExtension = fileURL.pathExtension.lowercased()
                                
                                if fileType == .all {
                                    files.append(fileURL)
                                } else if extensions.contains(pathExtension) {
                                    files.append(fileURL)
                                }
                            } catch {
                                print("Error reading file attributes: \(error)")
                            }
                        }
                    }
                }
            } else {
                do {
                    let contents = try fm.contentsOfDirectory(
                        at: folder,
                        includingPropertiesForKeys: [.isRegularFileKey, .isReadableKey],
                        options: [.skipsHiddenFiles]
                    )
                    
                    for fileURL in contents {
                        do {
                            let resourceValues = try fileURL.resourceValues(forKeys: [.isRegularFileKey, .isReadableKey])
                            guard resourceValues.isRegularFile == true else { continue }
                            guard resourceValues.isReadable == true else { continue }
                            
                            let pathExtension = fileURL.pathExtension.lowercased()
                            
                            if fileType == .all {
                                files.append(fileURL)
                            } else if extensions.contains(pathExtension) {
                                files.append(fileURL)
                            }
                        } catch {
                            print("Error reading file attributes: \(error)")
                        }
                    }
                } catch {
                    print("Error reading directory contents: \(error)")
                }
            }
            
            return files
        }.value
        
        guard !allFiles.isEmpty else {
            return []
        }
        
        let selectionCount = min(count, allFiles.count)
        let shuffled = allFiles.shuffled().prefix(selectionCount)
        
        return await withTaskGroup(of: FileSelectionResult.self) { group in
            for url in shuffled {
                group.addTask {
                    let thumb = await self.generateThumbnail(for: url, fileType: fileType)
                    return FileSelectionResult(url: url, thumbnail: thumb)
                }
            }
            
            var results: [FileSelectionResult] = []
            for await result in group {
                results.append(result)
            }
            return results
        }
    }
    
    nonisolated private func generateThumbnail(for url: URL, fileType: FileType) async -> NSImage? {
        switch fileType {
        case .video:
            return await generateVideoThumbnail(for: url)
        case .picture:
            return await generateImageThumbnail(for: url)
        case .music, .text, .pdf, .all:
            return await generateQuickLookThumbnail(for: url)
        }
    }
    
    nonisolated private func generateVideoThumbnail(for url: URL) async -> NSImage? {
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 640, height: 480)
        let time = CMTime(seconds: 1.0, preferredTimescale: 600)
        
        do {
            if #available(macOS 13.0, *) {
                let (image, _) = try await generator.image(at: time)
                return NSImage(cgImage: image, size: NSSize(width: image.width, height: image.height))
            } else {
                return try await withCheckedThrowingContinuation { continuation in
                    generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, image, _, result, error in
                        if let image = image {
                            let nsImage = NSImage(cgImage: image, size: NSSize(width: image.width, height: image.height))
                            continuation.resume(returning: nsImage)
                        } else {
                            continuation.resume(returning: nil)
                        }
                    }
                }
            }
        } catch {
            print("Thumbnail generation error for \(url.lastPathComponent): \(error)")
            return nil
        }
    }
    
    nonisolated private func generateImageThumbnail(for url: URL) async -> NSImage? {
        guard let image = NSImage(contentsOf: url) else {
            return await generateQuickLookThumbnail(for: url)
        }
        
        let maxSize: CGFloat = 640
        let originalSize = image.size
        
        var newSize = originalSize
        if originalSize.width > maxSize || originalSize.height > maxSize {
            let ratio = min(maxSize / originalSize.width, maxSize / originalSize.height)
            newSize = NSSize(width: originalSize.width * ratio, height: originalSize.height * ratio)
        }
        
        let resizedImage = NSImage(size: newSize)
        resizedImage.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: newSize))
        resizedImage.unlockFocus()
        
        return resizedImage
    }
    
    nonisolated private func generateQuickLookThumbnail(for url: URL) async -> NSImage? {
        let size = CGSize(width: 640, height: 480)
        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: size,
            scale: 1,
            representationTypes: .thumbnail
        )
        
        do {
            let thumbnail = try await QLThumbnailGenerator.shared.generateBestRepresentation(for: request)
            return thumbnail.nsImage
        } catch {
            return nil
        }
    }
    
    func copyFile(_ file: FileItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        if !pasteboard.writeObjects([file.url as NSPasteboardWriting]) {
            errorMessage = FileSelectionError.copyFailed.errorDescription
            showError = true
        }
    }
    
    func copyAllFiles() {
        guard !selectedFiles.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        let urls = selectedFiles.map { $0.url as NSPasteboardWriting }
        if !pasteboard.writeObjects(urls) {
            errorMessage = FileSelectionError.copyFailed.errorDescription
            showError = true
        }
    }
    
    func showInFinder(_ file: FileItem) {
        NSWorkspace.shared.activateFileViewerSelecting([file.url])
    }
    
    func copyPath(_ file: FileItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(file.url.path, forType: .string)
    }
}
