# Quink

macOS menu bar voice-to-text app. Press a hotkey, speak, and your words are transcribed and typed into any app.

## Features

- **Hotkey triggered** — configurable shortcut (default: `⌥ Space`) to start/stop recording
- **Two modes** — toggle mode or hold-to-talk
- **Auto input** — transcribed text is automatically typed at cursor position (with Accessibility permission) or copied to clipboard
- **Floating panel** — minimal recording indicator with waveform visualization
- **History & Favorites** — browse, search, and favorite past transcriptions
- **Audio export** — save original audio recordings

## Requirements

- macOS 14.0+
- Microphone permission
- Accessibility permission (optional, for auto-input)

## Build

```bash
# Debug build
swift build

# Release build
swift build -c release

# Build .app bundle and run
bash scripts/run.sh
```

## Tech Stack

- Swift 5.9 + SwiftUI
- AVAudioEngine for recording
- Apple Speech framework for transcription
- CGEvent for simulating keyboard input

## License

MIT
