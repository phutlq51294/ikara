//
//  FileUtils.swift
//  IKara
//
//  Created by admin on 19/11/25.
//

import Foundation

enum FileTypeEnum: String {
    case m4a = ".m4a"
    case mov = ".mov"
    case caf = ".caf"
    case mp4 = ".mp4"
    case mp3 = ".mp3"
    case txt = ".txt"
    case wav = ".wav"
    case svga = ".svga"
    case mid = ".mid"
    case kar = ".kar"
}

enum FolderEnum: String {
    case audioRecord = "audioRecord/"
    case download = "download/"
    case logcatIOS = "logcat/iOS/"
    case stickers = "stickers/"
    case cache = "cache/"
}

struct FilePrepareResult {
    let fileName: String
    let fileType: FileTypeEnum
    let destinationURL: URL
    let exists: Bool
}

enum FileUtils {

    // MARK: - Base Folder (Documents)
    static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    // MARK: - Create folder if needed
    @discardableResult
    static func createFolderIfNeeded(_ folder: FolderEnum) -> URL {
        let folderURL = documentsURL.appendingPathComponent(folder.rawValue)

        if !FileManager.default.fileExists(atPath: folderURL.path) {
            do {
                try FileManager.default.createDirectory(
                    at: folderURL,
                    withIntermediateDirectories: true,
                    attributes: nil
                )
            } catch {
                Logger.debug(message: error.localizedDescription)
            }
        }

        return folderURL
    }
}

extension FileUtils {
    // MARK: - File name without extension
    static func fileNameWithoutExtension(from urlString: String) -> String {
        guard let url = URL(string: urlString) else { return "" }
        return url.deletingPathExtension().lastPathComponent
    }

    // MARK: - File extension (string)
    static func fileExtension(from urlString: String) -> String {
        URL(string: urlString)?.pathExtension ?? ""
    }

    // MARK: - FileTypeEnum from URL
    static func fileType(from urlString: String) -> FileTypeEnum? {
        let ext = fileExtension(from: urlString).lowercased()
        return FileTypeEnum(rawValue: "." + ext)
    }
}

extension FileUtils {
    // MARK: - Create destination URL
    static func destinationURL(
        fileName: String,
        folder: FolderEnum,
        type: FileTypeEnum
    ) -> URL {
        let folderURL = createFolderIfNeeded(folder)
        let finalFileName = fileName + type.rawValue
        return folderURL.appendingPathComponent(finalFileName)
    }

    // MARK: - Check file exists
    static func fileExists(at url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path)
    }

    // MARK: - Remove file
    static func removeFile(at url: URL) {
        if fileExists(at: url) {
            do {
                try FileManager.default.removeItem(at: url)
            } catch {
                Logger.debug(message: error.localizedDescription)
            }
        }
    }

    // MARK: - Remove folder
    static func removeFolder(_ folder: FolderEnum) {
        let folderURL = documentsURL.appendingPathComponent(folder.rawValue)

        if fileExists(at: folderURL) {
            do {
                try FileManager.default.removeItem(at: folderURL)
            } catch {
                Logger.debug(message: error.localizedDescription)
            }
        }
    }
}

extension FileUtils {
    // MARK: - Prepare full file destination info (clean, gọn, tránh code trùng lặp)
    static func prepareFileDestination(
        from urlString: String,
        folder: FolderEnum
    ) -> FilePrepareResult? {

        guard let url = URL(string: urlString) else { return nil }

        let fileName = fileNameWithoutExtension(from: urlString)

        guard let fileType = fileType(from: urlString) else { return nil }

        let destinationURL = destinationURL(
            fileName: fileName,
            folder: folder,
            type: fileType
        )

        let exists = fileExists(at: destinationURL)

        return FilePrepareResult(
            fileName: fileName,
            fileType: fileType,
            destinationURL: destinationURL,
            exists: exists
        )
    }

    // MARK: - Get local file URL if exists
    static func localFileURL(
        from urlString: String,
        folder: FolderEnum
    ) -> URL? {

        guard let info = prepareFileDestination(from: urlString, folder: folder) else {
            return nil
        }

        return info.exists ? info.destinationURL : nil
    }

    // MARK: - Check downloaded
    static func isDownloaded(
        from urlString: String,
        folder: FolderEnum
    ) -> Bool {

        guard let info = prepareFileDestination(from: urlString, folder: folder) else {
            return false
        }

        return info.exists
    }
}
