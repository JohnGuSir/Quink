import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                // MARK: - Header
                headerSection

                // MARK: - Statistics Cards
                statisticsSection

                // MARK: - Recent Records
                recentSection
            }
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .center) {
            Text("Quink")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.purpleGradient)

            Spacer()

            HStack(spacing: 4) {
                KeyCapView(text: appState.hotkeyDisplayText)
                Text("开始录音")
                    .font(AppTheme.captionFont)
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Statistics
    private var statisticsSection: some View {
        HStack(spacing: AppTheme.cardSpacing) {
            StatCardView(
                value: "\(appState.statistics.totalDays)",
                label: "使用天数",
                icon: "calendar"
            )

            StatCardView(
                value: appState.statistics.formattedCharacters,
                label: "总文字数",
                icon: "character.cursor.ibeam"
            )
        }
    }

    // MARK: - Recent Records
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("最近记录")
                    .font(AppTheme.headlineFont)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        appState.selectedTab = .history
                    }
                } label: {
                    HStack(spacing: 2) {
                        Text("查看全部")
                            .font(AppTheme.captionFont)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(AppTheme.purple)
                }
                .buttonStyle(.plain)
            }

            if appState.recentRecords.isEmpty {
                EmptyStateView(
                    icon: "mic.fill",
                    title: "暂无记录",
                    subtitle: "按下 \(appState.hotkeyDisplayText) 开始语音输入"
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                VStack(spacing: AppTheme.cardSpacing) {
                    ForEach(appState.recentRecords) { record in
                        RecentRecordCard(record: record)
                    }
                }
            }
        }
    }
}

// MARK: - Stat Card
private struct StatCardView: View {
    let value: String
    let label: String
    let icon: String
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.purple.opacity(0.7))
                Spacer()
            }

            Text(value)
                .font(AppTheme.statNumberFont)
                .foregroundStyle(AppTheme.purpleGradient)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(label)
                .font(AppTheme.statLabelFont)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .softCard()
    }
}

// MARK: - Recent Record Card (Simplified)
private struct RecentRecordCard: View {
    let record: Record
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button {
            appState.copyText(record.text)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(record.text)
                    .font(AppTheme.bodyFont)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 8) {
                    Label(record.formattedTime, systemImage: "clock")
                    Label(record.formattedDuration, systemImage: "waveform")
                    Spacer()
                }
                .font(AppTheme.captionFont)
                .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .softCard()
        }
        .buttonStyle(.plain)
    }
}
