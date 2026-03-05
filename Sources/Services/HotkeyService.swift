import Cocoa
import Carbon
import Combine

class HotkeyService: ObservableObject {
    static let shared = HotkeyService()

    @Published var isListeningForNewHotkey = false

    var onHotkeyPressed: (() -> Void)?
    var onHotkeyReleased: (() -> Void)?
    var onNewHotkeyCaptured: ((Int, Int) -> Void)?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var localMonitor: Any?
    private var registeredKeyCode: Int = 49       // Space
    private var registeredModifiers: Int = 524288  // Option

    func register(keyCode: Int, modifiers: Int) {
        unregister()
        registeredKeyCode = keyCode
        registeredModifiers = modifiers
        setupEventTap()
    }

    func unregister() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
    }

    func startListeningForNewHotkey() {
        isListeningForNewHotkey = true
        // Use NSEvent local monitor to capture key presses within the app window
        // This works without accessibility permission
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard let self = self, self.isListeningForNewHotkey else { return event }

            let keyCode = Int(event.keyCode)
            let flags = Int(event.modifierFlags.rawValue) & 0xFFFF0000

            // Need at least one modifier key (Cmd/Option/Shift/Ctrl)
            if flags != 0 {
                DispatchQueue.main.async {
                    self.isListeningForNewHotkey = false
                    self.removeLocalMonitor()
                    self.onNewHotkeyCaptured?(keyCode, flags)
                }
                return nil // Consume the event
            }

            return event
        }
    }

    func stopListeningForNewHotkey() {
        isListeningForNewHotkey = false
        removeLocalMonitor()
    }

    private func removeLocalMonitor() {
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }

    private func setupEventTap() {
        let eventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue) | (1 << CGEventType.flagsChanged.rawValue)

        let callback: CGEventTapCallBack = { proxy, type, event, refcon -> Unmanaged<CGEvent>? in
            guard let refcon = refcon else { return Unmanaged.passRetained(event) }
            let service = Unmanaged<HotkeyService>.fromOpaque(refcon).takeUnretainedValue()
            return service.handleEvent(proxy: proxy, type: type, event: event)
        }

        let refcon = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: callback,
            userInfo: refcon
        ) else {
            print("[Hotkey] Failed to create event tap. Accessibility permission may be needed.")
            return
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passRetained(event)
        }

        let keyCode = Int(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = Int(event.flags.rawValue) & 0xFFFF0000

        // Check if it matches registered hotkey
        if keyCode == registeredKeyCode && flags == registeredModifiers {
            if type == .keyDown {
                DispatchQueue.main.async {
                    self.onHotkeyPressed?()
                }
                return nil
            } else if type == .keyUp {
                DispatchQueue.main.async {
                    self.onHotkeyReleased?()
                }
                return nil
            }
        }

        return Unmanaged.passRetained(event)
    }

    deinit {
        unregister()
        removeLocalMonitor()
    }
}
