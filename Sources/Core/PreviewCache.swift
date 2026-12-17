import CryptoKit
import Foundation

/// Previews renderizados sob demanda pelas extensões do Quick Look (sem indexador).
/// O nome carrega caminho + tamanho + data de modificação: arquivo alterado vira outro nome (cache invalida sozinho).
public enum PreviewCache {
    /// Home real do usuário (nas extensões em sandbox, `homeDirectoryForCurrentUser` aponta para o container).
    public static let directory: URL = {
        let home = getpwuid(getuid()).flatMap { String(validatingUTF8: $0.pointee.pw_dir) } ?? NSHomeDirectory()
        return URL(fileURLWithPath: home)
            .appendingPathComponent("Library/Application Support/3dSlicerRouter/previews", isDirectory: true)
    }()

    public static func name(for url: URL) -> String? {
        guard let values = try? URL(fileURLWithPath: url.path).resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey]),
              let size = values.fileSize, let modified = values.contentModificationDate else { return nil }
        return name(for: url, size: size, modified: modified)
    }

    static func name(for url: URL, size: Int, modified: Date) -> String {
        let path = url.resolvingSymlinksInPath().standardizedFileURL.path
        let digest = SHA256.hash(data: Data(path.utf8)).prefix(16).map { String(format: "%02x", $0) }.joined()
        // Exact Double precision, shared with SQLite; v2 also expires old all-plate previews.
        let stamp = String(modified.timeIntervalSince1970.bitPattern, radix: 16)
        return "\(digest)-v2-first-\(size)-\(stamp).png"
    }

    public static func cachedURL(for url: URL, directory: URL = directory) -> URL? {
        guard let name = name(for: url) else { return nil }
        let file = directory.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    @discardableResult
    public static func store(_ png: Data, for url: URL, directory: URL = directory, expectedName: String? = nil) -> URL? {
        guard let name = name(for: url) else { return nil }
        guard expectedName == nil || expectedName == name else { return nil }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let file = directory.appendingPathComponent(name)
        // Remove versões antigas do mesmo arquivo (mesmo prefixo de caminho).
        let prefix = String(name.prefix(32))
        for old in (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? [] where old.hasPrefix(prefix) && old != name {
            try? FileManager.default.removeItem(at: directory.appendingPathComponent(old))
        }
        guard (try? png.write(to: file, options: .atomic)) != nil else { return nil }
        prune(directory: directory, keeping: name)
        return file
    }

    /// Upper bound for the shared cache. Older images go first; Quick Look re-renders on demand.
    public static var maxFiles = 300
    public static var maxBytes = 120_000_000

    static func prune(directory: URL, keeping current: String) {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: keys) else { return }
        var entries = files.filter { $0.pathExtension == "png" }.compactMap { url -> (URL, Date, Int)? in
            guard let values = try? url.resourceValues(forKeys: Set(keys)) else { return nil }
            return (url, values.contentModificationDate ?? .distantPast, values.fileSize ?? 0)
        }
        var total = entries.reduce(0) { $0 + $1.2 }
        guard entries.count > maxFiles || total > maxBytes else { return }
        entries.sort { $0.1 < $1.1 }
        var count = entries.count
        for (url, _, bytes) in entries where count > maxFiles || total > maxBytes {
            if url.lastPathComponent == current { continue }
            try? FileManager.default.removeItem(at: url)
            count -= 1
            total -= bytes
        }
    }
}
