import AppKit
import QuickLookThumbnailing

/// Thumbnail do Finder para .3mf e .gcode, gerado só quando o Finder pede (arquivo salvo ou exibido).
/// - Small requests: the whole Router logo uses the destination slicer's colour.
/// - Larger requests: one cached first-plate image per file revision, shared with the Space preview.
final class ThumbnailProvider: QLThumbnailProvider {
    override func provideThumbnail(for request: QLFileThumbnailRequest, _ handler: @escaping (QLThumbnailReply?, Error?) -> Void) {
        let url = request.fileURL
        let box = request.maximumSize
        do {
            // Yield to Finder's default icon without caching a temporary thumbnail.
            try FileQuietPeriod.check(url)
            if RouterFileIcon.usesBrandIcon(maximumSize: box) {
                let document = try? RoutableDocument.read(url: url)
                let preferences = RoutingPreferences.read(for: url)
                let app = document?.expectedApp(record: preferences.record, mappings: preferences.mappings)
                let picture = RouterFileIcon.image(for: app)
                try FileQuietPeriod.check(url)
                let reply = QLThumbnailReply(contextSize: box) { () -> Bool in
                    picture.draw(in: NSRect(origin: .zero, size: box))
                    return true
                }
                reply.extensionBadge = ""
                handler(reply, nil)
                return
            }
            let image = try OnDemandPreview.image(for: url)
            let ratio = min(box.width / CGFloat(image.width), box.height / CGFloat(image.height))
            let size = CGSize(width: CGFloat(image.width) * ratio, height: CGFloat(image.height) * ratio)
            // currentContextDrawing já vem escalado para @2x; o CGContext cru não.
            let picture = NSImage(cgImage: image, size: size)
            handler(QLThumbnailReply(contextSize: size) { () -> Bool in
                picture.draw(in: NSRect(origin: .zero, size: size))
                return true
            }, nil)
        } catch {
            handler(nil, error)
        }
    }
}
