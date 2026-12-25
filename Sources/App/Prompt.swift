import AppKit
import UniformTypeIdentifiers

/// Diálogos nativos: escolher o fatiador e erros.
enum Prompt {
    struct Choice { let app: SlicerApp; let remember: Bool }

    static func choose(url: URL, info: ThreeMFInfo, reason: AskReason, suggested: SlicerApp?) -> Choice? {
        NSApp.activate(ignoringOtherApps: true)
        let detail: String
        switch reason {
        case .manual: detail = L10n.reasonManual(info.printerModel ?? L10n.notDeclared)
        case let .unknownPrinter(m): detail = L10n.reasonUnknown(m)
        case let .printerChanged(from, to): detail = L10n.reasonChanged(from ?? L10n.notDeclared, to)
        case .noPrinter: detail = L10n.reasonNoPrinter
        case let .appUnavailable(name): detail = L10n.reasonUnavailable(name)
        }
        let png = info.embeddedThumbnail.flatMap { try? ZipArchive(url: url).read($0) }
        let apps = SlicerApp.installed(suggested: suggested)
        let picker = SlicerPicker(title: L10n.openWhich(url.lastPathComponent), detail: detail,
                                  icon: png.flatMap(NSImage.init(data:)) ?? NSApp.applicationIconImage, apps: apps)
        picker.window.center()
        let response = NSApp.runModal(for: picker.window).rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        picker.window.orderOut(nil)
        let remember = picker.checkbox.state == .on
        if apps.indices.contains(response) { return Choice(app: apps[response], remember: remember) }
        if response == apps.count, let other = pickApplication() { return Choice(app: other, remember: remember) }
        return nil
    }

    // NSAlert can switch to a horizontal row as the filename or checkbox width changes.
    final class SlicerPicker: NSObject {
        let window: NSPanel
        let checkbox = NSButton(checkboxWithTitle: L10n.rememberForFile, target: nil, action: nil)
        let buttons: [NSButton]

        init(title: String, detail: String, icon: NSImage?, apps: [SlicerApp]) {
            buttons = (apps.map(\.name) + [L10n.otherApp, L10n.cancel]).map {
                NSButton(title: $0, target: nil, action: nil)
            }
            window = NSPanel(contentRect: .zero, styleMask: [.titled, .fullSizeContentView],
                             backing: .buffered, defer: false)
            super.init()
            window.title = title
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.isMovableByWindowBackground = true
            window.hidesOnDeactivate = false

            let textWidth: CGFloat = 296
            let header = NSStackView()
            header.orientation = .vertical
            header.alignment = .leading
            header.spacing = 10
            if let icon {
                let image = NSImageView(image: icon)
                image.imageScaling = .scaleProportionallyUpOrDown
                image.widthAnchor.constraint(equalToConstant: 48).isActive = true
                image.heightAnchor.constraint(equalToConstant: 48).isActive = true
                header.addArrangedSubview(image)
            }
            let heading = NSTextField(wrappingLabelWithString: title)
            heading.font = .boldSystemFont(ofSize: NSFont.systemFontSize)
            let description = NSTextField(wrappingLabelWithString: detail)
            for label in [heading, description] {
                label.preferredMaxLayoutWidth = textWidth
                label.widthAnchor.constraint(equalToConstant: textWidth).isActive = true
                header.addArrangedSubview(label)
            }
            checkbox.state = .on
            header.addArrangedSubview(checkbox)

            let column = NSStackView(views: [header] + buttons)
            column.orientation = .vertical
            column.alignment = .centerX
            column.edgeInsets = NSEdgeInsets(top: 20, left: 0, bottom: 16, right: 0)
            column.widthAnchor.constraint(equalToConstant: textWidth + 40).isActive = true
            column.spacing = 6
            column.setCustomSpacing(14, after: header)
            for (index, button) in buttons.enumerated() {
                button.tag = NSApplication.ModalResponse.alertFirstButtonReturn.rawValue + index
                button.target = self
                button.action = #selector(selectButton(_:))
                button.widthAnchor.constraint(equalToConstant: 232).isActive = true
                button.heightAnchor.constraint(equalToConstant: 28).isActive = true
            }
            buttons.first?.keyEquivalent = "\r"
            buttons.last?.keyEquivalent = "\u{1b}"
            column.layoutSubtreeIfNeeded()
            window.setContentSize(column.fittingSize)
            window.contentView = column
        }

        @objc private func selectButton(_ sender: NSButton) {
            NSApp.stopModal(withCode: .init(rawValue: sender.tag))
        }
    }

    enum AlreadyOpenChoice { case switchTo, reload, anotherCopy, cancel }

    /// O arquivo já é o projeto aberto numa instância do fatiador.
    static func alreadyOpen(url: URL, appName: String, appPath: String?, dirty: Bool) -> AlreadyOpenChoice {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = L10n.alreadyOpen(url.lastPathComponent, appName)
        alert.informativeText = dirty ? L10n.alreadyOpenDirty(appName) : L10n.alreadyOpenClean
        if let appPath { alert.icon = NSWorkspace.shared.icon(forFile: appPath) }
        alert.addButton(withTitle: L10n.switchTo(appName))
        alert.addButton(withTitle: L10n.reloadFromDisk)
        alert.addButton(withTitle: L10n.openAnotherCopy)
        alert.addButton(withTitle: L10n.cancel)
        switch alert.runModal() {
        case .alertFirstButtonReturn: return .switchTo
        case .alertSecondButtonReturn: return .reload
        case .alertThirdButtonReturn: return .anotherCopy
        default: return .cancel
        }
    }

    /// Seletor nativo de apps em /Applications.
    static func pickApplication() -> SlicerApp? {
        let panel = NSOpenPanel()
        panel.title = L10n.pickTitle
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        let bundle = Bundle(url: url)
        let name = (bundle?.object(forInfoDictionaryKey: "CFBundleName") as? String)
            ?? url.deletingPathExtension().lastPathComponent
        return SlicerApp(bundleID: bundle?.bundleIdentifier ?? "", path: url.path, name: name)
    }

    static func error(_ message: String, detail: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = message
        alert.informativeText = detail
        alert.runModal()
    }
}
