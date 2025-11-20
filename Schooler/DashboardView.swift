import SwiftUI

struct DashboardView: View {
    @State private var selectedPage: MenuPage = .grades
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.black : Color(.systemGray5)).ignoresSafeArea()
                VStack(spacing: 0) {
                    selectedPage.view
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach(MenuPage.allCases) { page in
                            Button(action: { selectedPage = page }) {
                                Image(systemName: selectedPage == page ? page.selectedSymbol : page.defaultSymbol)
                                    .font(.system(size: 22))
                                    .foregroundColor(selectedPage == page
                                        ? (colorScheme == .dark ? .white : Color(hex: "#004b87"))
                                        : (colorScheme == .dark ? .white : .black))
                                    .frame(width: 36, height: 36)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, 8)
                    .background(colorScheme == .dark ? Color(.systemGray6) : Color.white)
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}

enum MenuPage: String, CaseIterable, Identifiable {
    case grades = "Grades"
    case transcript = "Transcript"
    case attendance = "Attendance"
    case profile = "Profile"

    var id: String { rawValue }

    var title: String {
        rawValue
    }

    var defaultSymbol: String {
        switch self {
        case .grades: return "books.vertical"
        case .transcript: return "text.document"
        case .attendance: return "person.badge.clock"
        case .profile: return "person.crop.circle"
        }
    }

    var selectedSymbol: String {
        switch self {
        case .grades: return "books.vertical.fill"
        case .transcript: return "text.document.fill"
        case .attendance: return "person.badge.clock.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }

    @ViewBuilder
    var view: some View {
        switch self {
        case .grades:
            GradesView()
        case .transcript:
            TranscriptView()
        case .attendance:
            AttendanceView()
        case .profile:
            ProfileView()
        }
    }
}

#Preview {
    DashboardView()
}
