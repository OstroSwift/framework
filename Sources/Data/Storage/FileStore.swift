import Foundation
import os

/// Structured file system helper.
/// Reads and writes `Codable` values to standard app directories using JSON encoding.
///
/// ```swift
/// // Write
/// try container.fileStore.save(report, as: "report.json", in: .documents)
///
/// // Read
/// let report = try container.fileStore.load(Report.self, from: "report.json", in: .documents)
///
/// // Delete
/// try container.fileStore.delete(filename: "report.json", in: .documents)
/// ```
struct FileStore: Sendable {

    // MARK: - Directory

    enum Directory: Sendable {
        /// User-visible documents — backed up by iCloud/Time Machine.
        case documents
        /// Temporary data the system may purge — NOT backed up.
        case caches
        /// Cleared between launches.
        case temp
        /// App-specific support files — backed up, hidden from user.
        case appSupport

        var url: URL {
            switch self {
            case .documents:  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            case .caches:     FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            case .temp:       FileManager.default.temporaryDirectory
            case .appSupport: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            }
        }
    }

    // MARK: - Errors

    enum FileStoreError: Error, LocalizedError {
        case encodingFailed(Error)
        case decodingFailed(Error)
        case fileNotFound(String)

        var errorDescription: String? {
            switch self {
            case .encodingFailed(let e):  return "Encoding failed: \(e.localizedDescription)"
            case .decodingFailed(let e):  return "Decoding failed: \(e.localizedDescription)"
            case .fileNotFound(let name): return "File not found: '\(name)'"
            }
        }
    }

    // MARK: - API

    func save<T: Encodable>(_ value: T, as filename: String, in directory: Directory) throws {
        let url = resolve(filename, in: directory)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        do {
            try JSONEncoder().encode(value).write(to: url, options: .atomic)
        } catch {
            throw FileStoreError.encodingFailed(error)
        }
    }

    func load<T: Decodable>(_ type: T.Type, from filename: String, in directory: Directory) throws -> T {
        let url = resolve(filename, in: directory)
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw FileStoreError.fileNotFound(filename)
        }
        do {
            return try JSONDecoder().decode(type, from: Data(contentsOf: url))
        } catch {
            throw FileStoreError.decodingFailed(error)
        }
    }

    func delete(filename: String, in directory: Directory) throws {
        let url = resolve(filename, in: directory)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.removeItem(at: url)
    }

    func exists(filename: String, in directory: Directory) -> Bool {
        FileManager.default.fileExists(atPath: resolve(filename, in: directory).path)
    }

    func url(for filename: String, in directory: Directory) -> URL {
        resolve(filename, in: directory)
    }

    // MARK: - Private

    private func resolve(_ filename: String, in directory: Directory) -> URL {
        directory.url.appendingPathComponent(filename)
    }
}
