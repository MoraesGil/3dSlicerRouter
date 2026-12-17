import CoreGraphics
import Foundation

/// One preview image per file revision, produced only when Quick Look asks for it.
/// No disk scan, no index: Finder requests a thumbnail or preview after a file is saved or shown,
/// and the result is cached by path + size + modification date (see `PreviewCache`).
public enum OnDemandPreview {
    /// Cached images are always this size so thumbnails and the Space preview share one render.
    public static let side: CGFloat = 1024

    /// Serial: a process renders at most one mesh at a time. Concurrent Finder requests queue up
    /// instead of multiplying CPU threads and resident meshes.
    private static let queue = DispatchQueue(label: "com.moraesdev.3dslicerrouter.render", qos: .userInitiated)

    typealias Admit = (URL, (_ checkpoint: @escaping () throws -> Void) throws -> CGImage) throws -> CGImage

    /// Heavy geometry goes through `PreviewGate` (one slot shared by both extensions, resource checks).
    /// When the Mac is busy: the slicer's embedded image if any, else `PreviewGate.Busy`. Nothing is
    /// cached then, so the next request with the Mac free renders the real image.
    static func image(for url: URL, cacheDirectory: URL = PreviewCache.directory, admit: Admit = PreviewGate.run) throws -> CGImage {
        try queue.sync { try autoreleasepool { try produce(url, cacheDirectory: cacheDirectory, admit: admit) } }
    }

    static func produce(_ url: URL, cacheDirectory: URL, admit: Admit) throws -> CGImage {
        let values = try FileQuietPeriod.check(url)
        let bytes = values.fileSize ?? .max
        guard let modified = values.contentModificationDate else { throw RenderError.encode }
        let revision = PreviewCache.name(for: url, size: bytes, modified: modified)
        if let cached = PreviewCache.cachedURL(for: url, directory: cacheDirectory)
            .flatMap({ try? Data(contentsOf: $0) }).flatMap(PreviewRenderer.decode) { return cached }

        let size = CGSize(width: side, height: side)
        let image: CGImage
        if url.pathExtension.lowercased() == "gcode" {
            let meta = try GCode.metadata(url: url)
            // The slicer's own image is current for a G-code: it is written in the same save.
            if let embedded = meta.thumbnail.flatMap(PreviewRenderer.decode) { return embedded }
            guard bytes <= PreviewRenderer.maxRenderBytes else { throw RenderError.tooLarge }
            image = try admit(url) { check in try PreviewRenderer.renderGCode(url: url, info: meta.info, size: size, checkpoint: check) }
        } else {
            let zip = try ZipArchive(url: url)
            let info = try ThreeMF.info(zip: zip)
            do {
                image = try admit(url) { check in
                    try PreviewRenderer.thumbnail(url: url, info: info, size: size, cacheDirectory: cacheDirectory, checkpoint: check)
                }
            } catch is PreviewGate.Busy {
                guard let embedded = info.embeddedThumbnail.flatMap({ try? zip.read($0) }).flatMap(PreviewRenderer.decode) else { throw PreviewGate.Busy() }
                return embedded
            }
        }
        // A save during the render must not cache an image under the new revision.
        try FileQuietPeriod.check(url)
        if revision == PreviewCache.name(for: url), let png = try? PreviewRenderer.encode(image) {
            PreviewCache.store(png, for: url, directory: cacheDirectory, expectedName: revision)
        }
        return image
    }
}
