import SwiftUI

enum AttendanceType: CaseIterable {
    case present, absent, excused, tardy, inSchoolSusp, outSchoolSusp, excusedTardy, unexcusedTardy
   
    var color: Color {
        switch self {
        case .present: return .green
        case .absent: return .red
        case .excused: return .orange
        case .tardy: return .yellow
        case .inSchoolSusp: return .purple
        case .outSchoolSusp: return .pink
        case .excusedTardy: return .blue
        case .unexcusedTardy: return .gray
        }
    }
}

struct DayAttendance {
    let day: Int
    let type: AttendanceType?
}

struct AttendanceView: View {
    @State private var currentDate = Date()
   
    var attendanceData: [DayAttendance] {
        var data: [DayAttendance] = []
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentDate)
        guard let firstOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else { return [] }
       
        // August 2025 coloring
        if components.year == 2025 && components.month == 8 {
            for day in range {
                let date = calendar.date(from: DateComponents(year: 2025, month: 8, day: day))!
                let weekday = calendar.component(.weekday, from: date)
               
                if weekday == 1 || weekday == 7 {
                    // Skip weekends
                    data.append(DayAttendance(day: day, type: nil))
                } else if [3, 12, 18, 21].contains(day) {
                    // Absences on days 3, 12, 18, 21
                    data.append(DayAttendance(day: day, type: .absent))
                } else if day == 7 {
                    // Excused tardy on day 7
                    data.append(DayAttendance(day: day, type: .excusedTardy))
                } else {
                    data.append(DayAttendance(day: day, type: .present))
                }
            }
        } else {
            // Default: no coloring
            for day in range {
                data.append(DayAttendance(day: day, type: nil))
            }
        }
        return data
    }
   
    var body: some View {
        VStack(spacing: 16) {
           
            topBar
           
            // Month selector with rounded rectangle
            HStack {
                Button(action: {
                    currentDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
               
                Spacer()
               
                Text(monthYearString(from: currentDate))
                    .font(.title3)
                    .bold()
                    .foregroundColor(.white)
               
                Spacer()
               
                Button(action: {
                    currentDate = Calendar.current.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
                }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .background(Color(hex: "#004b87"))
            .cornerRadius(12)
            .shadow(radius: 2)
            .padding(.horizontal)
           
            CalendarGridView(currentDate: currentDate, attendanceData: attendanceData)
                .padding(.horizontal)
           
            // Legend title in blue rounded rectangle
            Text("Legend")
                .font(.system(size: 20))
                .bold()
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 20)
                .padding()
                .background(Color(hex: "#004b87"))
                .cornerRadius(12)
                .padding(.horizontal)
           
            // Actual legend
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        legendItem(color: .green, label: "Present")
                        legendItem(color: .orange, label: "Excused")
                        legendItem(color: .purple, label: "In-School Suspension")
                        legendItem(color: .blue, label: "Excused Tardy")
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 4) {
                        legendItem(color: .red, label: "Absent")
                        legendItem(color: .yellow, label: "Tardy")
                        legendItem(color: .pink, label: "Out-of-School Suspension")
                        legendItem(color: .gray, label: "Unexcused Tardy")
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .shadow(radius: 2)
            .padding(.horizontal)
           
            Spacer()
        }
        .edgesIgnoringSafeArea(.top)
        .background(Color(.systemBackground))
    }
   
    private var topBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(hex: "#004b87"))
                .frame(height: 62)
                .ignoresSafeArea(edges: .top)
           
            HStack {
                Text("Attendance")
                    .font(.title)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color(hex: "#004b87"))
        }
    }
   
    func legendItem(color: Color, label: String) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
            Text(label)
                .font(.subheadline)
        }
    }
   
    func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

struct CalendarGridView: View {
    let currentDate: Date
    let attendanceData: [DayAttendance]
    var calendar = Calendar.current
   
    var gridDays: [DayAttendance?] {
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentDate))!
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let offset = firstWeekday - 1
        return Array(repeating: nil, count: offset) + attendanceData.map { Optional($0) }
    }
   
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                Text(day)
                    .font(.subheadline)
                    .bold()
                    .frame(maxWidth: .infinity)
            }
           
            ForEach(gridDays.indices, id: \.self) { i in
                if let dayAttendance = gridDays[i] {
                    Text("\(dayAttendance.day)")
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(dayAttendance.type?.color.opacity(0.5) ?? Color.gray.opacity(0.1))
                        .cornerRadius(8)
                } else {
                    Text("")
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
            }
        }
    }
}

struct AttendanceView_Previews: PreviewProvider {
    static var previews: some View {
        AttendanceView()
    }
}
