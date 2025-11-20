import SwiftUI

struct TranscriptView: View {
    @State private var selectedYear: String? = nil
    @Namespace private var animation
    
    let years = ["2024-2025", "2023-2024", "2022-2023", "2021-2022"]
    
    // Hardcoded transcript data (2022–2023)
    let transcriptHeaders = ["Class", "Q1", "Q2", "S1 Exam", "S1", "Q3", "Q4", "S2 Exam", "S2"]
    let transcriptData: [[String]] = [
        ["English 9", "A", "B+", "B", "A-", "A-", "A", "A", "A"],
        ["Algebra I", "C", "B-", "C+", "C+", "B", "A-", "A-", "B+"],
        ["Biology", "B+", "B", "B", "B", "B+", "C+", "B-", "B-"],
        ["World History", "A-", "A", "A", "A", "B+", "B", "B", "B+"],
        ["Physical Education", "A", "A", "N/A", "A", "A", "A", "N/A", "A"],
        ["Spanish I", "B-", "C+", "C", "C+", "C+", "B-", "B", "C+"],
        ["Intro to Computer Science", "A", "A", "A", "A", "A", "A", "A", "A"],
        ["Ceramics I", "A", "A-", "B+", "A-", "A", "A", "A", "A"]
    ]
    
    // Calculate max class name width
    var maxClassNameWidth: CGFloat {
        let maxLength = transcriptData.map { $0[0].count }.max() ?? 0
        return CGFloat(maxLength) * 9.5
    }
    
    // Color code grades
    private func gradeColor(for grade: String) -> Color {
        switch grade {
        case "A", "A+":
            return Color(hex: "#2d5a3d")
        case "A-":
            return Color(hex: "#3a6b4a")
        case "B+":
            return Color(hex: "#5a7a2d")
        case "B":
            return Color(hex: "#6b8c3a")
        case "B-":
            return Color(hex: "#7a9a4a")
        case "C+":
            return Color(hex: "#8b7a2d")
        case "C":
            return Color(hex: "#a68a3a")
        case "C-":
            return Color(hex: "#b5995a")
        case "N/A":
            return Color(.secondarySystemBackground)
        default:
            return Color(hex: "#004b87")
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background view (main content)
                VStack(spacing: 0) {
                    topBar
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            // GPA Boxes
                            HStack(spacing: 16) {
                                gpaBox(title: "Unweighted GPA", value: "3.75")
                                gpaBox(title: "Weighted GPA", value: "4.25")
                            }
                            .padding(.horizontal)
                            
                            // Year Tabs
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(years, id: \.self) { year in
                                    Button(action: {
                                        withAnimation(.spring()) {
                                            selectedYear = year
                                        }
                                    }) {
                                        Text(year)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(Color(.secondarySystemBackground))
                                            .cornerRadius(12)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                    }
                    
                    Spacer()
                }
                .edgesIgnoringSafeArea(.top)
                .navigationBarHidden(true)
                .zIndex(1)
                
                // Conditional overlay with transition
                if let year = selectedYear {
                    ZStack {
                        // Dimmed background
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    selectedYear = nil
                                }
                            }

                        // Main overlay content
                        VStack(spacing: 0) {
                            // Top bar with close button
                            HStack {
                                Button(action: {
                                    withAnimation(.spring()) {
                                        selectedYear = nil
                                    }
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.white)
                                        .padding(.leading)
                                }

                                Spacer()

                                Text(year)
                                    .font(.title2)
                                    .bold()
                                    .foregroundColor(.white)

                                Spacer()
                                // Spacer for symmetry
                                Image(systemName: "xmark.circle.fill")
                                    .opacity(0)
                                    .padding(.trailing)
                            }
                            .padding(.vertical, 12)
                            .background(Color(hex: "#004b87"))

                            // Transcript content
                            transcriptContent(for: year)
                                .padding(.top)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black)
                        .ignoresSafeArea()
                    }
                    .transition(.move(edge: .trailing))
                    .zIndex(2)
                }
            }
        }
    }
    
    // Extract transcript content into a separate view for reuse
    private func transcriptContent(for year: String) -> some View {
        Group {
            if year == "2022-2023" {
                ScrollView([.horizontal, .vertical]) {
                    VStack(spacing: 0) {
                        // Header row
                        HStack(spacing: 0) {
                            Text("Class")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(6)
                                .frame(width: maxClassNameWidth, alignment: .leading)
                                .background(Color(hex: "#00365f"))
                                .overlay(
                                    Rectangle()
                                        .frame(width: 1)
                                        .foregroundColor(.white),
                                    alignment: .trailing
                                )
                            
                            ForEach(Array(transcriptHeaders.dropFirst()), id: \.self) { header in
                                Text(header)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .frame(width: 100, alignment: .center)
                                    .background(Color(hex: "#00365f"))
                                    .overlay(
                                        Rectangle()
                                            .frame(width: 1)
                                            .foregroundColor(.white),
                                        alignment: .trailing
                                    )
                            }
                        }
                        
                        // Data rows
                        ForEach(transcriptData, id: \.self) { row in
                            HStack(spacing: 0) {
                                Text(row[0])
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .frame(width: maxClassNameWidth, alignment: .leading)
                                    .background(Color(hex: "#004b87"))
                                    .overlay(
                                        Rectangle()
                                            .frame(width: 1)
                                            .foregroundColor(.white),
                                        alignment: .trailing
                                    )
                                
                                ForEach(Array(row.enumerated()), id: \.offset) { index, cell in
                                    if index > 0 {
                                        Text(cell)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                            .padding(6)
                                            .frame(width: 100, alignment: .center)
                                            .background(gradeColor(for: cell))
                                            .overlay(
                                                Rectangle()
                                                    .frame(width: 1)
                                                    .foregroundColor(.white),
                                                alignment: .trailing
                                            )
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                // Placeholder for other years
                Text(year)
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
            }
        }
    }
    
    private func gpaBox(title: String, value: String) -> some View {
        VStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            Text(value)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, minHeight: 100)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    private var topBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(hex: "#004b87"))
                .frame(height: 62)
                .ignoresSafeArea(edges: .top)

            HStack {
                Text("Transcript")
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
}

#Preview {
    TranscriptView()
}
