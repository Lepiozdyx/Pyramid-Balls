import SwiftUI

// MARK: - Tab Model

enum Tab: String, CaseIterable {
    case home = "Home"
    case archive = "Archive"
    case qna = "Q&A"
    case stats = "Stats"
    case profile = "Profile"
    
    var iconName: String {
        switch self {
        case .home:    return "house.fill"
        case .archive: return "clock.arrow.circlepath"
        case .qna:     return "scope"
        case .stats:   return "chart.bar.fill"
        case .profile: return "person"
        }
    }
}

// MARK: - Colors

extension Color {
    static let tabBarBg = Color(red: 0.12, green: 0.10, blue: 0.25)
    static let darkBg   = Color(red: 0.08, green: 0.06, blue: 0.18)
    static let accent   = Color(red: 1.0, green: 0.78, blue: 0.0)
    static let inactive = Color.white.opacity(0.6)
}

// MARK: - Main View

struct TabBarView: View {
    @State private var selectedTab: Tab = .home
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.darkBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case .home:    HomeView()
                    case .archive: ArchiveView()
                    case .qna:     QnAView()
                    case .stats:   StatsView()
                    case .profile: ProfileView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                HStack {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        Spacer()
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: tab.iconName)
                                    .font(.system(size: 22, weight: .medium))
                                    .frame(height: 26)
                                Text(tab.rawValue)
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundColor(selectedTab == tab ? .accent : .inactive)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 40.fitH)
                .background(
                    Color.tabBarBg
                        .shadow(color: .black.opacity(0.4), radius: 10, y: -4)
                )
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
