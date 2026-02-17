import SwiftUI
import AVKit
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var viewModel = FileSelectionViewModel()
    @State private var sidebarWidth: CGFloat = 320
    
    var body: some View {
        HSplitView {
            SidebarView(viewModel: viewModel)
                .frame(minWidth: 280, idealWidth: 320, maxWidth: 350)
            
            FileGridView(viewModel: viewModel)
                .frame(minWidth: 600)
        }
        .frame(minWidth: 1000, minHeight: 650)
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "An unknown error occurred")
        }
    }
}

struct SidebarView: View {
    @ObservedObject var viewModel: FileSelectionViewModel
    @State private var isTargeted = false
    @State private var sourceHover = false
    @State private var fileTypeHover = false
    @State private var numberHover = false
    @State private var defaultsHover = false
    

    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection
            
            sourceDirectorySection
                .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
                    handleDrop(providers: providers)
                }
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        sourceHover = hovering
                    }
                }
            
            fileTypeSection
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        fileTypeHover = hovering
                    }
                }
            
            numberOfFilesSection
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        numberHover = hovering
                    }
                }
            
            searchOptionsSection
            
            defaultSettingsSection
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        defaultsHover = hovering
                    }
                }
            
            runButtonSection
            
            if !viewModel.selectedFiles.isEmpty {
                copyAllSection
            }
            
            Spacer(minLength: 10)
        }
        .padding(20)
        .frame(minWidth: 300, maxWidth: 350)
        .frame(maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    private var headerSection: some View {
        Text("File Roulette")
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.blue, Color.purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .padding(.bottom, 4)
    }
    
    private var sourceDirectorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Source Directory", systemImage: "folder.badge.plus")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            
            DropZoneView(isTargeted: isTargeted, isHovered: sourceHover) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(sourceHover ? Color.blue.opacity(0.15) : Color.blue.opacity(0.08))
                            .frame(width: 44, height: 44)
                        
                        Group {
                            if viewModel.selectedFolder == nil && !isTargeted {
                                Image(systemName: "arrow.down.doc.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.blue.opacity(0.6))
                            } else {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(sourceHover ? .blue : .blue.opacity(0.7))
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        if let folder = viewModel.selectedFolder {
                            Text(folder.lastPathComponent)
                                .font(.system(size: 13, weight: .medium))
                                .lineLimit(1)
                            Text(folder.path)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        } else {
                            Text("Drag & Drop folder here")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            Text("or click the button to browse")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary.opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: { viewModel.selectFolder() }) {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .padding(10)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 66)
        }
    }
    
    private var fileTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("File Type", systemImage: "doc.on.doc.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            
            HoverableCard(isHovered: fileTypeHover) {
                VStack(spacing: 8) {
                    Picker("", selection: $viewModel.selectedFileType) {
                        ForEach(FileType.allCases) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if viewModel.selectedFileType != .all {
                        Text("Extensions: \(viewModel.selectedFileType.extensions.joined(separator: ", "))")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(12)
            }
        }
    }
    
    private var numberOfFilesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Number of Files", systemImage: "slider.horizontal.3")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            
            HoverableCard(isHovered: numberHover) {
                HStack(spacing: 12) {
                    Stepper(value: $viewModel.fileCount, in: 1...10000) {
                        TextField("Count", value: $viewModel.fileCount, format: .number)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .frame(minWidth: 50)
                    }
                    
                    Button(action: {
                        withAnimation {
                            viewModel.fileCount = 5
                        }
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary.opacity(0.6))
                }
                .padding(12)
            }
        }
    }
    
    private var searchOptionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Search Options", systemImage: "magnifyingglass")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            
            HoverableCard(isHovered: false) {
                Toggle(isOn: $viewModel.isRecursive) {
                    HStack(spacing: 8) {
                        Image(systemName: viewModel.isRecursive ? "folder.badge.gearshape" : "folder")
                            .font(.system(size: 14))
                            .foregroundColor(viewModel.isRecursive ? .blue : .secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Search Subfolders")
                                .font(.system(size: 12, weight: .medium))
                            Text(viewModel.isRecursive ? "Includes all nested folders" : "Only current folder")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .toggleStyle(.switch)
                .controlSize(.small)
                .padding(12)
            }
        }
    }
    
    private var defaultSettingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Default Settings", systemImage: "gearshape.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            
            HoverableCard(isHovered: defaultsHover) {
                VStack(alignment: .leading, spacing: 8) {
                    Button(action: {
                        viewModel.resetToDefaults()
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset to Defaults")
                        }
                        .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    
                    Text("Path: Home • Type: Video • Count: 5")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                .padding(12)
            }
        }
    }
    
    private var runButtonSection: some View {
        Button(action: {
            viewModel.runRandomSelection()
        }) {
            HStack {
                if viewModel.isScanning {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: "play.fill")
                }
                Text("Run Roulette")
                    .font(.system(size: 14, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(ModernAccentButtonStyle())
        .disabled(viewModel.isScanning || viewModel.selectedFolder == nil)
    }
    
    private var copyAllSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Found: \(viewModel.selectedFiles.count) files")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
            }
            
            Button(action: {
                viewModel.copyAllFiles()
            }) {
                HStack {
                    Image(systemName: "doc.on.doc")
                    Text("Copy All Files")
                        .font(.system(size: 11, weight: .medium))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
               isDirectory.boolValue {
                DispatchQueue.main.async {
                    if viewModel.isAccessible(url: url) {
                        viewModel.selectedFolder = url
                    } else {
                        viewModel.errorMessage = FileSelectionError.folderNotAccessible(url).errorDescription
                        viewModel.showError = true
                    }
                }
            }
        }
        return true
    }
}

struct HoverableCard<Content: View>: View {
    let isHovered: Bool
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovered ? Color.blue.opacity(0.08) : Color(nsColor: .controlBackgroundColor).opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isHovered ? Color.blue.opacity(0.3) : Color.gray.opacity(0.15), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.15), value: isHovered)
    }
}

struct DropZoneView<Content: View>: View {
    let isTargeted: Bool
    let isHovered: Bool
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isTargeted ? Color.blue : (isHovered ? Color.blue.opacity(0.4) : Color.gray.opacity(0.25)),
                        style: StrokeStyle(lineWidth: isTargeted ? 2 : 1, dash: isTargeted ? [] : [5])
                    )
            )
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isTargeted ? Color.blue.opacity(0.12) : (isHovered ? Color.blue.opacity(0.05) : Color(nsColor: .controlBackgroundColor).opacity(0.5)))
            )
            .animation(.easeInOut(duration: 0.2), value: isTargeted)
            .animation(.easeInOut(duration: 0.15), value: isHovered)
    }
}

struct ModernAccentButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        isEnabled 
                            ? (configuration.isPressed 
                                ? LinearGradient(colors: [Color.blue.opacity(0.85), Color.blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [Color.blue, Color.blue.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            : LinearGradient(colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            )
            .foregroundStyle(.white)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .shadow(color: configuration.isPressed ? .clear : Color.blue.opacity(0.25), radius: configuration.isPressed ? 0 : 8, x: 0, y: 4)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

enum FileViewMode: String, CaseIterable {
    case thumbnail = "Thumbnail"
    case list = "List"
}

struct FileGridView: View {
    @ObservedObject var viewModel: FileSelectionViewModel
    @State private var viewMode: FileViewMode = .thumbnail
    
    let columns = [
        GridItem(.adaptive(minimum: 280, maximum: 400), spacing: 16)
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            if !viewModel.selectedFiles.isEmpty {
                viewModeToggle
            }
            
            Group {
                if viewMode == .thumbnail {
                    thumbnailView
                } else {
                    listView
                }
            }
        }
        .overlay {
            if viewModel.selectedFiles.isEmpty && !viewModel.isScanning {
                VStack(spacing: 16) {
                    Image(systemName: "folder.badge.questionmark")
                        .font(.system(size: 56))
                        .foregroundStyle(.tertiary)
                    Text("Select a folder and run selection")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text("to see files here")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
    
    private var viewModeToggle: some View {
        HStack {
            Spacer()
            Picker("", selection: $viewMode) {
                Image(systemName: "square.grid.2x2")
                    .tag(FileViewMode.thumbnail)
                Image(systemName: "list.bullet")
                    .tag(FileViewMode.list)
            }
            .pickerStyle(.segmented)
            .frame(width: 80)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.95))
    }
    
    private var thumbnailView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.selectedFiles) { file in
                    FileItemView(
                        file: file,
                        onCopy: { viewModel.copyFile(file) },
                        onShowInFinder: { viewModel.showInFinder(file) },
                        onCopyPath: { viewModel.copyPath(file) },
                        onDoubleClick: { NSWorkspace.shared.open(file.url) }
                    )
                }
            }
            .padding()
        }
    }
    
    private var listView: some View {
        List(viewModel.selectedFiles) { file in
            FileListRowView(
                file: file,
                onDoubleClick: { NSWorkspace.shared.open(file.url) }
            )
        }
        .listStyle(.inset(alternatesRowBackgrounds: true))
    }
}

struct FileItemView: View {
    let file: FileItem
    let onCopy: () -> Void
    let onShowInFinder: () -> Void
    let onCopyPath: () -> Void
    let onDoubleClick: () -> Void
    @State private var player: AVPlayer?
    @State private var showCopiedAlert = false
    @State private var showPathCopiedAlert = false
    @State private var isHovering = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                if file.fileType == .video, let player = player {
                    CustomVideoPlayer(player: player)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(nsColor: .controlBackgroundColor))
                        
                        if let thumb = file.thumbnail {
                            Image(nsImage: thumb)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else {
                            VStack(spacing: 12) {
                                Image(systemName: file.systemIcon)
                                    .font(.system(size: 48))
                                    .foregroundStyle(.tertiary)
                                
                                Text(file.displayType)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.secondary)
                                
                                Text(file.fileExtension.uppercased())
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.gray.opacity(0.15))
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
                
                if isHovering {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text(file.displayType)
                                .font(.system(size: 11, weight: .medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.ultraThinMaterial)
                                .cornerRadius(6)
                                .padding(10)
                        }
                    }
                }
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .onAppear {
                if file.fileType == .video {
                    self.player = AVPlayer(url: file.url)
                }
            }
            .onHover { hovering in
                isHovering = hovering
            }
            .onTapGesture(count: 2) {
                onDoubleClick()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(file.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(file.url.path)
                    .font(.system(size: 12, weight: .medium))
                
                HStack {
                    Text(file.fileExtension.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    HStack(spacing: 6) {
                        Button(action: onShowInFinder) {
                            Image(systemName: "folder")
                                .font(.system(size: 11))
                        }
                        .buttonStyle(.plain)
                        .help("Show in Finder")
                        
                        Button(action: {
                            onCopyPath()
                            showPathCopiedAlert = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showPathCopiedAlert = false
                            }
                        }) {
                            Image(systemName: showPathCopiedAlert ? "checkmark.circle.fill" : "link")
                                .font(.system(size: 11))
                                .foregroundColor(showPathCopiedAlert ? .green : .primary)
                        }
                        .buttonStyle(.plain)
                        .help("Copy file path")
                        
                        Button(action: {
                            onCopy()
                            showCopiedAlert = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showCopiedAlert = false
                            }
                        }) {
                            Image(systemName: showCopiedAlert ? "checkmark.circle.fill" : "doc.on.doc")
                                .font(.system(size: 11))
                                .foregroundColor(showCopiedAlert ? .green : .primary)
                        }
                        .buttonStyle(.plain)
                        .help("Copy file to clipboard")
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct CustomVideoPlayer: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.player = player
        view.controlsStyle = .inline
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {
        if view.player != player {
            view.player = player
        }
    }
}

struct FileListRowView: View {
    let file: FileItem
    let onDoubleClick: () -> Void
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .frame(width: 40, height: 40)
                
                if let thumb = file.thumbnail {
                    Image(nsImage: thumb)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 36, height: 36)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } else {
                    Image(systemName: file.systemIcon)
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .font(.system(size: 13, weight: .medium))
                
                Text(file.fileExtension.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button(action: {
                    NSWorkspace.shared.activateFileViewerSelecting([file.url])
                }) {
                    Image(systemName: "folder")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .help("Show in Finder")
                
                Button(action: {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(file.url.path, forType: .string)
                }) {
                    Image(systemName: "link")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .help("Copy path")
            }
            .opacity(isHovering ? 1 : 0.5)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            onDoubleClick()
        }
        .onHover { hovering in
            isHovering = hovering
        }
    }
}
