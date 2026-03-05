import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var records: [Record] = []
    @Published var selectedTab: TabItem = .home
    @Published var recordingState: RecordingState = .hidden
    @Published var isRecording: Bool = false
    @Published var toastMessage: String?
    @Published var showToast: Bool = false

    // Settings
    @AppStorage("hotkey_keyCode") var hotkeyKeyCode: Int = 49
    @AppStorage("hotkey_modifiers") var hotkeyModifiers: Int = 524288
    @AppStorage("record_mode") var recordMode: String = "toggle"
    @AppStorage("launch_at_login") var launchAtLogin: Bool = false
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    // Services
    let audioRecorder = AudioRecorderService.shared
    let audioPlayer = AudioPlayerService.shared
    let permissionService = PermissionService.shared
    let hotkeyService = HotkeyService.shared
    let persistence = PersistenceService.shared

    private var cancellables = Set<AnyCancellable>()
    private var hideWorkItem: DispatchWorkItem?

    var statistics: AppStatistics {
        let uniqueDays = Set(records.map { Calendar.current.startOfDay(for: $0.createdAt) }).count
        let totalChars = records.reduce(0) { $0 + $1.text.count }
        return AppStatistics(totalDays: uniqueDays, totalCharacters: totalChars)
    }

    var hotkeyDisplayText: String {
        var parts: [String] = []
        let mods = hotkeyModifiers
        if mods & 1048576 != 0 { parts.append("\u{2318}") }
        if mods & 524288 != 0 { parts.append("\u{2325}") }
        if mods & 131072 != 0 { parts.append("\u{21E7}") }
        if mods & 262144 != 0 { parts.append("\u{2303}") }

        let keyName: String
        let keyMap: [Int: String] = [
            // Letters
            0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X",
            8: "C", 9: "V", 11: "B", 12: "Q", 13: "W", 14: "E", 15: "R",
            16: "Y", 17: "T", 18: "1", 19: "2", 20: "3", 21: "4", 22: "6",
            23: "5", 24: "=", 25: "9", 26: "7", 27: "-", 28: "8", 29: "0",
            30: "]", 31: "O", 32: "U", 33: "[", 34: "I", 35: "P",
            37: "L", 38: "J", 39: "'", 40: "K", 41: ";", 42: "\\",
            43: ",", 44: "/", 45: "N", 46: "M", 47: ".",
            // Special keys
            36: "Return", 48: "Tab", 49: "Space", 50: "`", 51: "Delete",
            53: "Escape",
            // F keys
            96: "F5", 97: "F6", 98: "F7", 99: "F3", 100: "F8",
            101: "F9", 103: "F11", 105: "F13", 107: "F14",
            109: "F10", 111: "F12", 113: "F15",
            118: "F4", 120: "F2", 122: "F1",
            // Arrow & navigation
            123: "←", 124: "→", 125: "↓", 126: "↑",
            115: "Home", 116: "PageUp", 117: "⌦", 119: "End", 121: "PageDown",
        ]
        keyName = keyMap[hotkeyKeyCode] ?? "Key(\(hotkeyKeyCode))"
        parts.append(keyName)
        return parts.joined(separator: " ")
    }

    var favoriteRecords: [Record] {
        records.filter { $0.isFavorite }
    }

    var recentRecords: [Record] {
        Array(records.sorted { $0.createdAt > $1.createdAt }.prefix(3))
    }

    init() {
        // Load persisted records
        records = persistence.loadRecords()
        setupHotkey()
        observeRecorderForPanel()
    }

    // MARK: - Hotkey Setup

    func setupHotkey() {
        hotkeyService.onHotkeyPressed = { [weak self] in
            self?.handleHotkeyPressed()
        }
        hotkeyService.onHotkeyReleased = { [weak self] in
            self?.handleHotkeyReleased()
        }
        hotkeyService.register(keyCode: hotkeyKeyCode, modifiers: hotkeyModifiers)
    }

    func updateHotkey(keyCode: Int, modifiers: Int) {
        hotkeyKeyCode = keyCode
        hotkeyModifiers = modifiers
        hotkeyService.register(keyCode: keyCode, modifiers: modifiers)
    }

    // MARK: - Recording Flow

    private func handleHotkeyPressed() {
        if recordMode == "toggle" {
            if isRecording {
                stopRecordingAndTranscribe()
            } else {
                startRecording()
            }
        } else {
            // Hold mode - start on press
            if !isRecording {
                startRecording()
            }
        }
    }

    private func handleHotkeyReleased() {
        if recordMode == "hold" && isRecording {
            stopRecordingAndTranscribe()
        }
    }

    func startRecording() {
        guard permissionService.microphoneGranted else {
            showToastMessage("请先开启麦克风权限")
            return
        }

        // Cancel any pending hide timer from previous session
        cancelPendingHide()

        do {
            try audioRecorder.startRecording()
            isRecording = true
            recordingState = .recording
            RecordingPanelController.shared.show(
                content: RecordingFloatPanelContent(appState: self)
            )
        } catch {
            showToastMessage("录音启动失败: \(error.localizedDescription)")
        }
    }

    func stopRecordingAndTranscribe() {
        guard let result = audioRecorder.stopRecording() else {
            print("[Recording] stopRecording returned nil")
            return
        }
        isRecording = false
        recordingState = .transcribing

        // Update floating panel (compact for transcribing)
        RecordingPanelController.shared.show(
            content: RecordingFloatPanelContent(appState: self)
        )

        let audioURL = result.url
        let audioDuration = result.duration
        print("[Recording] Stopped. File: \(audioURL.path), Duration: \(audioDuration)s")

        // Transcribe
        Task { @MainActor in
            do {
                let text = try await SpeechRecognitionService.shared.transcribe(audioURL: audioURL)

                if text.isEmpty {
                    print("[Transcribe] Empty result")
                    recordingState = .failure("未识别到语音")
                    showAutoHidePanel(delay: 2.0)
                    return
                }

                print("[Transcribe] Success: \(text.prefix(50))...")

                // Save to history
                let record = Record(
                    id: UUID(),
                    text: text,
                    audioFilePath: audioURL.path,
                    duration: audioDuration,
                    createdAt: Date(),
                    isFavorite: false,
                    language: SpeechRecognitionService.shared.detectLanguage(text: text),
                    outputMethod: permissionService.accessibilityGranted ? "input" : "clipboard"
                )

                records.insert(record, at: 0)
                persistence.saveRecords(records)

                // Always copy to clipboard first
                outputText(text)

                let message = permissionService.accessibilityGranted ? "已输入" : "已复制到剪贴板"
                recordingState = .success(message)
                showAutoHidePanel(delay: 1.5)
            } catch {
                print("[Transcribe] Error: \(error.localizedDescription)")
                recordingState = .failure(error.localizedDescription)
                showAutoHidePanel(delay: 2.0)
            }
        }
    }

    private func outputText(_ text: String) {
        // Always copy to clipboard
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        print("[Output] Copied to clipboard: \(text.prefix(30))...")

        // Check accessibility status fresh and auto-paste if available
        permissionService.checkAccessibility()
        if permissionService.accessibilityGranted {
            // Give clipboard time to settle, then simulate paste into active app
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.simulatePaste()
            }
        }
    }

    private func simulatePaste() {
        let source = CGEventSource(stateID: .combinedSessionState)
        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false) else {
            print("[Output] Failed to create CGEvent for paste")
            return
        }
        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        keyDown.post(tap: .cghidEventTap)
        keyUp.post(tap: .cghidEventTap)
        print("[Output] Simulated Cmd+V paste")
    }

    private func showAutoHidePanel(delay: TimeInterval) {
        cancelPendingHide()

        RecordingPanelController.shared.show(
            content: RecordingFloatPanelContent(appState: self)
        )

        let workItem = DispatchWorkItem { [weak self] in
            self?.recordingState = .hidden
            RecordingPanelController.shared.hide()
        }
        hideWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }

    private func cancelPendingHide() {
        hideWorkItem?.cancel()
        hideWorkItem = nil
    }

    private func observeRecorderForPanel() {
        // Forward audioLevels changes to trigger SwiftUI updates in the floating panel.
        // The panel's RecordingFloatPanelContent observes this AppState via @ObservedObject,
        // so we just need to notify that AppState changed when audio levels update.
        audioRecorder.$audioLevels
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, self.isRecording else { return }
                self.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    // MARK: - Record Actions

    func toggleFavorite(_ record: Record) {
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index].isFavorite.toggle()
            persistence.saveRecords(records)
            showToastMessage(records[index].isFavorite ? "已收藏" : "已取消收藏")
        }
    }

    func deleteRecord(_ record: Record) {
        persistence.deleteAudioFile(for: record)
        records.removeAll { $0.id == record.id }
        persistence.saveRecords(records)
        showToastMessage("已删除")
    }

    func copyText(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        showToastMessage("已复制")
    }

    func exportAudio(record: Record) {
        guard let path = record.audioFilePath, FileManager.default.fileExists(atPath: path) else {
            showToastMessage("音频文件不存在")
            return
        }

        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.audio]
        savePanel.nameFieldStringValue = "recording_\(record.formattedTime).m4a"

        savePanel.begin { response in
            if response == .OK, let url = savePanel.url {
                do {
                    try FileManager.default.copyItem(atPath: path, toPath: url.path)
                    DispatchQueue.main.async {
                        self.showToastMessage("已导出")
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.showToastMessage("导出失败")
                    }
                }
            }
        }
    }

    func showToastMessage(_ message: String) {
        toastMessage = message
        showToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
            withAnimation(.easeOut(duration: 0.3)) {
                self?.showToast = false
            }
        }
    }

    func clearAllData() {
        audioPlayer.stop()
        persistence.clearAllData()
        records.removeAll()
        showToastMessage("已清除所有数据")
    }

    func storageSize() -> String {
        persistence.storageSize()
    }
}

enum TabItem: Int, CaseIterable {
    case home = 0
    case history
    case favorites
    case settings

    var title: String {
        switch self {
        case .home: return "首页"
        case .history: return "历史"
        case .favorites: return "收藏"
        case .settings: return "设置"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .history: return "clock.arrow.circlepath"
        case .favorites: return "star.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

enum RecordingState {
    case hidden
    case recording
    case transcribing
    case success(String)
    case failure(String)

    var isHidden: Bool {
        if case .hidden = self { return true }
        return false
    }
}

enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case microphone
    case accessibility
    case complete
}
