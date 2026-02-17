# File Roulette

<p align="center">
  <img src="Assets/logo.png" alt="File Roulette Logo" width="128" height="128">
</p>

<p align="center">
  <a href="https://github.com/hritupon/FileRoulette/releases">
    <img src="https://img.shields.io/github/v/release/hritupon/FileRoulette?include_prereleases&label=latest" alt="GitHub release">
  </a>
  <a href="https://github.com/hritupon/FileRoulette/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/hritupon/FileRoulette" alt="License">
  </a>
  <a href="https://github.com/hritupon/FileRoulette/actions">
    <img src="https://img.shields.io/github/actions/workflow/status/hritupon/FileRoulette/swift" alt="Build Status">
  </a>
  <a href="https://swift.org">
    <img src="https://img.shields.io/badge/Swift-5.9+-orange.svg" alt="Swift Version">
  </a>
  <a href="https://macos.com">
    <img src="https://img.shields.io/badge/macOS-13+-blue.svg" alt="macOS Version">
  </a>
</p>

File Roulette is a sleek and powerful macOS application that helps you randomly select files from any folder. Whether you need to pick a random sample of videos, music, images, or any other file type, File Roulette makes it effortless with beautiful thumbnail previews and flexible search options.

![App Screenshot](Assets/screenshot-main.png)

## Features

### 🎲 Random Selection
- Randomly select any number of files (1-10,000) from your chosen folder
- Supports recursive search through subfolders or current folder only

### 📁 Multiple File Types
- **Video**: mp4, mov, mkv, avi, wmv, flv, m4v, webm
- **Music**: mp3, wav, flac, aac, m4a, ogg, wma
- **Pictures**: jpg, jpeg, png, gif, svg, tiff, tif, raw, bmp, webp, heic
- **Text**: txt, md, csv, docx, rtf, doc, odt
- **PDF**: All PDF files
- **All**: Select from all file types

### 🖼️ View Modes
- **Thumbnail View**: See beautiful previews of your selected files
- **List View**: Quick overview with file details

### 👆 Drag & Drop
- Simply drag a folder onto the app to select it as your source
- Or use the browse button to find your folder

### 🔍 Flexible Search
- Toggle recursive search on/off
- Search through nested subfolders or just the current directory

### 📂 Quick Actions
- Double-click any file to open it with your default application
- Copy individual files or all selected files to clipboard
- Show files in Finder
- Copy file paths

## Screenshots

### Launch Screen
![Launch Screen](Assets/screenshot-launch.png)

### Thumbnail View
![Thumbnail View](Assets/screenshot-thumbnail.png)

### List View
![List View](Assets/screenshot-list.png)

### Different File Types
![File Types](Assets/screenshot-file-types.png)

## Requirements

- **macOS 13.0 (Ventura)** or later
- **Xcode 15.0+** (for building from source)

## Installation

### Option 1: Download Pre-built App

1. Go to the [Releases](https://github.com/hritupon/FileRoulette/releases) page
2. Download the latest `File Roulette.app.zip`
3. Unzip and move `File Roulette.app` to your Applications folder
4. Right-click the app and select "Open" (first time only to bypass Gatekeeper)

### Option 2: Build from Source

```bash
# Clone the repository
git clone https://github.com/hritupon/FileRoulette.git
cd FileRoulette

# Build the release version
swift build -c release

# Or use the package script
./package_app.sh
```

The app will be created as `File Roulette.app` in the project directory.

## Usage

1. **Select Source Folder**: Drag and drop a folder onto the app, or click the browse button to select a folder
2. **Choose File Type**: Select what type of files you want to search for (Video, Music, Picture, etc.)
3. **Set Number of Files**: Choose how many random files you want to select
4. **Configure Search**: Toggle recursive search if you want to include subfolders
5. **Run Selection**: Click "Run Roulette" to randomly select files
6. **View Results**: Browse through your randomly selected files in Thumbnail or List view
7. **Take Action**: Double-click to open, copy to clipboard, or show in Finder

## Keyboard Shortcuts

| Action | Shortcut |
|--------|----------|
| Open file | Double-click |
| Copy file | Cmd+C |
| Show in Finder | Cmd+Shift+R |

## Architecture

File Roulette is built using:

- **SwiftUI** - Modern declarative UI framework
- **AVFoundation** - Video thumbnail generation
- **QuickLookThumbnailing** - Fast thumbnail previews
- **UniformTypeIdentifiers** - File type detection

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - UI Framework
- [AppIcon](https://developer.apple.com/design/human-interface-guidelines/app-icons) - macOS Human Interface Guidelines

---

<p align="center">
  Made with ❤️ for macOS
</p>
