import SwiftUI

struct RecordCardView: View {
    let record: Record
    var showActions: Bool = true
    var isFavoriteOnly: Bool = false

    @EnvironmentObject var appState: AppState
    @ObservedObject private var audioPlayer = AudioPlayerService.shared
    @Environment(\.colorScheme) var colorScheme
    @State private var showDeleteAlert: Bool = false

    private var isPlayingThis: Bool {
        audioPlayer.isPlaying && audioPlayer.currentRecordId == record.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // MARK: - Text Content
            Text(record.text)
                .font(AppTheme.bodyFont)
                .foregroundColor(.primary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            // MARK: - Info Row
            HStack(spacing: 8) {
                Label(record.formattedTime, systemImage: "clock")
                Label(record.formattedDuration, systemImage: "waveform")
                Spacer()
            }
            .font(AppTheme.captionFont)
            .foregroundColor(.secondary)

            // MARK: - Action Buttons
            if showActions {
                Divider()
                    .opacity(0.3)

                HStack(spacing: 4) {
                    // Play / Pause
                    Button {
                        audioPlayer.togglePlayback(record: record)
                    } label: {
                        Image(systemName: isPlayingThis ? "pause.fill" : "play.fill")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(SoftIconButtonStyle(color: AppTheme.purple))
                    .help(isPlayingThis ? "暂停" : "播放")
                    .disabled(!record.hasAudioFile)
                    .opacity(record.hasAudioFile ? 1 : 0.4)

                    // Copy
                    Button {
                        appState.copyText(record.text)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(SoftIconButtonStyle(color: AppTheme.purple))
                    .help("复制文本")

                    // Download / Export
                    Button {
                        appState.exportAudio(record: record)
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(SoftIconButtonStyle(color: AppTheme.purple))
                    .help("导出音频")
                    .disabled(!record.hasAudioFile)
                    .opacity(record.hasAudioFile ? 1 : 0.4)

                    Spacer()

                    // Favorite
                    Button {
                        appState.toggleFavorite(record)
                    } label: {
                        Image(systemName: record.isFavorite ? "star.fill" : "star")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(SoftIconButtonStyle(
                        color: record.isFavorite ? AppTheme.favorite : AppTheme.purple
                    ))
                    .help(record.isFavorite ? "取消收藏" : "收藏")

                    // Delete
                    Button {
                        showDeleteAlert = true
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(SoftIconButtonStyle(color: AppTheme.error))
                    .help("删除")
                }
            }
        }
        .softCard()
        .alert("确认删除", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                appState.deleteRecord(record)
            }
        } message: {
            Text("删除后无法恢复，确定要删除这条记录吗？")
        }
    }
}
