import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    private var groupedRecords: [(key: String, records: [Record])] {
        Self.groupedByDate(appState.favoriteRecords)
    }

    private static func groupedByDate(_ records: [Record]) -> [(key: String, records: [Record])] {
        let sorted = records.sorted { $0.createdAt > $1.createdAt }
        let grouped = Dictionary(grouping: sorted) { $0.dateSectionKey }
        let keys = sorted.map { $0.dateSectionKey }
        let uniqueKeys = keys.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }
        return uniqueKeys.map { key in (key: key, records: grouped[key] ?? []) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HStack {
                Text("收藏夹")
                    .font(.system(size: 16, weight: .bold, design: .rounded))

                Spacer()

                Text("共\(appState.favoriteRecords.count)条")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // MARK: - Content
            if appState.favoriteRecords.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "star",
                    title: "暂无收藏",
                    subtitle: "在历史记录中点击星标收藏重要内容"
                )
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8, pinnedViews: []) {
                        ForEach(groupedRecords, id: \.key) { group in
                            Section {
                                ForEach(group.records) { record in
                                    RecordCardView(record: record, showActions: true, isFavoriteOnly: true)
                                        .padding(.horizontal, 16)
                                }
                            } header: {
                                HStack {
                                    Text(group.key)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.gray)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                                .padding(.bottom, 4)
                            }
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(AppState())
        .frame(width: 360, height: 520)
}
