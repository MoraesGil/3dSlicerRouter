import Cocoa
import QuickLookUI

/// Quick Look (espaço / painel de preview do Finder) para .3mf e .gcode.
/// Shows the same cached first-plate image as the thumbnail. No live 3D scene stays in memory,
/// and the image is rendered only when Quick Look asks for this file revision.
final class PreviewViewController: NSViewController, QLPreviewingController {
    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 900, height: 700))
    }

    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                // Finder can request this preview when its preview pane selects a file.
                let image = try OnDemandPreview.image(for: url)
                DispatchQueue.main.async {
                    self?.show(image: image)
                    handler(nil)
                }
            } catch {
                DispatchQueue.main.async { handler(error) }
            }
        }
    }

    private func show(image: CGImage) {
        view.subviews.forEach { $0.removeFromSuperview() }
        let imageView = NSImageView(frame: view.bounds)
        imageView.autoresizingMask = [.width, .height]
        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.image = NSImage(cgImage: image, size: .zero)
        view.addSubview(imageView)
    }
}
