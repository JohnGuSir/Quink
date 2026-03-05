import Cocoa
import SwiftUI

// MARK: - Transparent NSHostingView

/// NSHostingView subclass that strips all system-injected background views,
/// ensuring a fully transparent window with only SwiftUI content visible.
class TransparentHostingView<Content: View>: NSHostingView<Content> {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // Must strip backgrounds after the view is in the window hierarchy
        stripSystemBackgrounds(from: self)
    }

    override func layout() {
        super.layout()
        stripSystemBackgrounds(from: self)
    }

    private func stripSystemBackgrounds(from view: NSView) {
        if let effectView = view as? NSVisualEffectView {
            effectView.state = .inactive
            effectView.material = .underWindowBackground
            effectView.isEmphasized = false
            effectView.alphaValue = 0
        }
        for subview in view.subviews {
            stripSystemBackgrounds(from: subview)
        }
    }
}

// MARK: - Panel Controller

class RecordingPanelController {
    static let shared = RecordingPanelController()

    private var panel: NSPanel?
    private var isShowing = false

    private let panelWidth: CGFloat = 240
    private let panelHeight: CGFloat = 80

    private var showToken: UInt = 0
    private var lastPosition: NSPoint?

    func show(content: some View) {
        showToken &+= 1

        if panel == nil {
            createPanel()
        }

        NSAnimationContext.beginGrouping()
        NSAnimationContext.current.duration = 0
        panel?.alphaValue = 1
        NSAnimationContext.endGrouping()

        let hosting = TransparentHostingView(rootView: AnyView(content))
        hosting.frame = NSRect(x: 0, y: 0, width: panelWidth, height: panelHeight)
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = .clear

        panel?.contentView = hosting

        if !isShowing {
            panel?.setContentSize(NSSize(width: panelWidth, height: panelHeight))
            positionPanel()
            panel?.makeKeyAndOrderFront(nil)
            panel?.orderFrontRegardless()
            isShowing = true
        }
    }

    func hide() {
        let token = showToken
        lastPosition = panel?.frame.origin
        isShowing = false

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.25
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel?.animator().alphaValue = 0
        } completionHandler: { [weak self] in
            guard let self = self else { return }
            guard self.showToken == token else { return }
            self.panel?.orderOut(nil)
            self.panel?.alphaValue = 1
        }
    }

    private func createPanel() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: panelWidth, height: panelHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false

        self.panel = panel
    }

    private func positionPanel() {
        if let lastPosition = lastPosition {
            panel?.setFrameOrigin(lastPosition)
            return
        }

        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.visibleFrame

        let x = screenFrame.midX - panelWidth / 2
        let y = screenFrame.minY + 24

        panel?.setFrameOrigin(NSPoint(x: x, y: y))
    }
}
