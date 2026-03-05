import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Page Content
                Group {
                    switch appState.selectedTab {
                    case .home:
                        HomeView()
                    case .history:
                        HistoryView()
                    case .favorites:
                        FavoritesView()
                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Tab Bar
                TabBarView()
            }

            // Toast Overlay
            if appState.showToast, let message = appState.toastMessage {
                ToastView(message: message)
                    .padding(.bottom, AppTheme.tabBarHeight + 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(100)
            }
        }
        .frame(
            minWidth: AppTheme.windowWidth, maxWidth: .infinity,
            minHeight: AppTheme.windowHeight, maxHeight: .infinity
        )
        .background(AppTheme.popoverBackground(colorScheme))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: appState.showToast)
    }
}

// MARK: - Tab Bar
struct TabBarView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.rawValue) { tab in
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        appState.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: .medium))
                            .symbolRenderingMode(.hierarchical)

                        Text(tab.title)
                            .font(AppTheme.smallFont)
                    }
                    .foregroundColor(appState.selectedTab == tab ? AppTheme.purple : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: AppTheme.tabBarHeight)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(alignment: .top) {
                    Divider().opacity(0.3)
                }
        }
    }
}
