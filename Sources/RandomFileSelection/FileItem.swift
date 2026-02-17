import Foundation
import AppKit

struct FileItem: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    let name: String
    let fileType: FileType
    var thumbnail: NSImage?
    
    init(url: URL, fileType: FileType, thumbnail: NSImage? = nil) {
        self.url = url
        self.name = url.lastPathComponent
        self.fileType = fileType
        self.thumbnail = thumbnail
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: FileItem, rhs: FileItem) -> Bool {
        lhs.id == rhs.id
    }
    
    var fileExtension: String {
        return url.pathExtension.lowercased()
    }
    
    var displayType: String {
        switch fileType {
        case .video:
            return "Video"
        case .music:
            return "Music"
        case .picture:
            return "Image"
        case .text:
            return "Document"
        case .pdf:
            return "PDF"
        case .all:
            return fileExtension.uppercased()
        }
    }
    
    var systemIcon: String {
        switch fileType {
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
            return "doc"
        }
    }
}
