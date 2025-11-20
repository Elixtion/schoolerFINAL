// MARK: - Main Grades View
import SwiftUI

struct GradesView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedQuarter: Int = 1
    @State private var selectedClass: ClassGrade? = nil
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging: Bool = false
    
    // Predict mode state
    @State private var isPredictMode: Bool = false
    @State private var temporaryAssignments: [Assignment] = []
    @State private var modifiedAssignments: [UUID: Assignment] = [:]
    @State private var classSavedData: [String: ClassPredictionData] = [:]
    
    // Detail view state
    @State private var selectedCategory: String = "All Items"
    @State private var sortOption: SortOption = .dueDateLatest
    @State private var showingAssignmentEditor: Bool = false
    @State private var editingAssignment: Assignment? = nil
    @State private var showingGradeBreakdown = false
    
    // Cached assignments
    @State private var cachedAssignments: [String: [Assignment]] = [:]
    
    private let gradesService = GradesService()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                baseView
                    .animation(.easeInOut(duration: 0.3), value: selectedClass)
                
                if let classGrade = selectedClass {
                    DetailViewWrapper(
                        classGrade: classGrade,
                        geometry: geometry,
                        dragOffset: dragOffset,
                        isDragging: isDragging,
                        selectedCategory: $selectedCategory,
                        sortOption: $sortOption,
                        cachedAssignments: getCachedAssignments(for: classGrade),
                        isPredictMode: $isPredictMode,
                        temporaryAssignments: $temporaryAssignments,
                        modifiedAssignments: $modifiedAssignments,
                        showingAssignmentEditor: $showingAssignmentEditor,
                        editingAssignment: $editingAssignment,
                        classSavedData: $classSavedData,
                        showingGradeBreakdown: $showingGradeBreakdown,
                        onDismiss: dismissDetailView,
                        onDragChanged: handleDragChanged,
                        onDragEnded: { handleDragEnded($0, geometry: geometry) }
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .trailing)
                    ))
                    .animation(.easeInOut(duration: 0.3), value: selectedClass)
                    .zIndex(1)
                }
            }
            .background(colorScheme == .dark ? Color.black : Color(.systemGray5))
            .onAppear { cacheAllAssignments() }
        }
    }
    
    // MARK: - Subviews
    
    private var baseView: some View {
        VStack(spacing: 0) {
            topBar
            mainView
        }
    }
    
    private var topBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppConstants.primaryColor)
                .frame(height: 0)
                .ignoresSafeArea(.all, edges: .top)
            
            HStack {
                Text("Grades")
                    .font(.title)
                    .bold()
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: { print("Refresh tapped") }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(AppConstants.primaryColor)
        }
    }
    
    private var mainView: some View {
        VStack(spacing: 0) {
            quarterSelector
            classCards
        }
        .padding(.bottom, 10)
    }
    
    private var quarterSelector: some View {
        HStack {
            ForEach(1...4, id: \.self) { quarter in
                Button(action: { selectedQuarter = quarter }) {
                    Text("Q\(quarter)")
                        .font(.subheadline)
                        .bold()
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity)
                        .background(
                            selectedQuarter == quarter
                            ? AppConstants.primaryColor
                            : (colorScheme == .dark ? Color(.secondarySystemBackground) : Color.white)
                        )
                        .foregroundColor(selectedQuarter == quarter ? .white : .primary)
                        .cornerRadius(6)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical)
    }
    
    private var classCards: some View {
        VStack(spacing: 8) {
            ForEach(Array(MockData.grades.enumerated()), id: \.1.name) { index, classGrade in
                ClassCard(
                    classGrade: classGrade,
                    period: index + 1,
                    grade: displayGrade(for: classGrade),
                    onTap: { selectClass(classGrade) }
                )
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Helper Methods
    
    private func selectClass(_ classGrade: ClassGrade) {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedClass = classGrade
        }
    }
    
    private func dismissDetailView() {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedClass = nil
            isDragging = false
            dragOffset = .zero
            isPredictMode = false
            temporaryAssignments = []
            modifiedAssignments = [:]
        }
    }
    
    private func handleDragChanged(_ value: DragGesture.Value) {
        if value.translation.width > 0 {
            isDragging = true
            dragOffset = value.translation
        }
    }
    
    private func handleDragEnded(_ value: DragGesture.Value, geometry: GeometryProxy) {
        let threshold = geometry.size.width * 0.35
        if value.translation.width > threshold {
            withAnimation(.easeInOut(duration: 0.3)) {
                dragOffset = CGSize(width: geometry.size.width, height: 0)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                dismissDetailView()
            }
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                dragOffset = .zero
                isDragging = false
            }
        }
    }
    
    private func cacheAllAssignments() {
        for classGrade in MockData.grades {
            if cachedAssignments[classGrade.name] == nil {
                cachedAssignments[classGrade.name] = gradesService.getAssignments(for: classGrade)
            }
        }
    }
    
    private func getCachedAssignments(for classGrade: ClassGrade) -> [Assignment] {
        if let cached = cachedAssignments[classGrade.name] {
            return cached
        } else {
            let assignments = gradesService.getAssignments(for: classGrade)
            cachedAssignments[classGrade.name] = assignments
            return assignments
        }
    }
    
    private func displayGrade(for classGrade: ClassGrade) -> String {
        let assignments = getCachedAssignments(for: classGrade)
        if assignments.isEmpty {
            return "NA"
        } else {
            let calculatedGrade = gradesService.calculateGrade(from: assignments, for: classGrade.name)
            return String(format: "%.0f", calculatedGrade)
        }
    }
}

// MARK: - Class Card Component

struct ClassCard: View {
    let classGrade: ClassGrade
    let period: Int
    let grade: String
    let onTap: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Period \(period)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(classGrade.name)
                        .font(.callout)
                        .foregroundColor(.primary)
                        .bold()
                }
                
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(grade == "NA" ?
                              (colorScheme == .dark ? Color(.systemGray5) : Color.white) :
                              classGrade.color)
                    
                    Text(grade)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(grade == "NA" ? .primary : .white)
                        .padding(.horizontal, 8)
                }
                .frame(minWidth: 75, maxHeight: .infinity)
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
            )
        }
    }
}

// MARK: - Detail View Wrapper

struct DetailViewWrapper: View {
    let classGrade: ClassGrade
    let geometry: GeometryProxy
    let dragOffset: CGSize
    let isDragging: Bool
    @Binding var selectedCategory: String
    @Binding var sortOption: SortOption
    let cachedAssignments: [Assignment]
    @Binding var isPredictMode: Bool
    @Binding var temporaryAssignments: [Assignment]
    @Binding var modifiedAssignments: [UUID: Assignment]
    @Binding var showingAssignmentEditor: Bool
    @Binding var editingAssignment: Assignment?
    @Binding var classSavedData: [String: ClassPredictionData]
    @Binding var showingGradeBreakdown: Bool
    let onDismiss: () -> Void
    let onDragChanged: (DragGesture.Value) -> Void
    let onDragEnded: (DragGesture.Value) -> Void
    
    var body: some View {
        DetailView(
            classGrade: classGrade,
            geometry: geometry,
            selectedCategory: $selectedCategory,
            sortOption: $sortOption,
            cachedAssignments: cachedAssignments,
            isPredictMode: $isPredictMode,
            temporaryAssignments: $temporaryAssignments,
            modifiedAssignments: $modifiedAssignments,
            showingAssignmentEditor: $showingAssignmentEditor,
            editingAssignment: $editingAssignment,
            classSavedData: $classSavedData,
            showingGradeBreakdown: $showingGradeBreakdown,
            onDismiss: onDismiss
        )
        .offset(x: dragOffset.width)
        .disabled(isDragging)
        .gesture(
            DragGesture()
                .onChanged(onDragChanged)
                .onEnded(onDragEnded)
        )
    }
}

// MARK: - Detail View

struct DetailView: View {
    let classGrade: ClassGrade
    let geometry: GeometryProxy
    @Binding var selectedCategory: String
    @Binding var sortOption: SortOption
    let cachedAssignments: [Assignment]
    @Binding var isPredictMode: Bool
    @Binding var temporaryAssignments: [Assignment]
    @Binding var modifiedAssignments: [UUID: Assignment]
    @Binding var showingAssignmentEditor: Bool
    @Binding var editingAssignment: Assignment?
    @Binding var classSavedData: [String: ClassPredictionData]
    @Binding var showingGradeBreakdown: Bool
    let onDismiss: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingSaveAlert = false
    @State private var showingLoadAlert = false
    
    private let gradesService = GradesService()
    
    private var currentClassSavedData: ClassPredictionData {
        classSavedData[classGrade.name] ?? ClassPredictionData()
    }
    
    private var hasSavedChanges: Bool {
        classSavedData[classGrade.name] != nil
    }
    
    private var effectiveAssignments: [Assignment] {
        var assignments = cachedAssignments
        
        // Apply modifications to existing assignments
        assignments = assignments.map { assignment in
            modifiedAssignments[assignment.id] ?? assignment
        }
        
        // Add temporary assignments
        assignments.append(contentsOf: temporaryAssignments)
        
        return assignments
    }
    
    private var calculatedGrade: Double {
        gradesService.calculateGrade(from: effectiveAssignments, for: classGrade.name)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DetailHeader(title: classGrade.name, onDismiss: onDismiss)
            
            Spacer().frame(height: 24)
            
            ScrollView(showsIndicators: true) {
                VStack(alignment: .leading, spacing: 20) {
                    gradeSection
                    
                    AssignmentSection(
                        assignments: effectiveAssignments,
                        originalAssignments: cachedAssignments,
                        selectedCategory: $selectedCategory,
                        sortOption: $sortOption,
                        isPredictMode: $isPredictMode,
                        temporaryAssignments: $temporaryAssignments,
                        modifiedAssignments: $modifiedAssignments,
                        showingAssignmentEditor: $showingAssignmentEditor,
                        editingAssignment: $editingAssignment
                    )
                }
            }
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .background(colorScheme == .dark ? Color.black : Color(.systemGray6))
        .onAppear { resetFilters() }
        .sheet(isPresented: $showingAssignmentEditor) {
            AssignmentEditorView(
                assignment: editingAssignment,
                selectedCategory: selectedCategory,
                originalAssignments: cachedAssignments,
                onSave: handleAssignmentSave
            )
        }
        .sheet(isPresented: $showingGradeBreakdown) {
            GradeBreakdownView(
                classGrade: classGrade,
                assignments: effectiveAssignments
            )
        }
        .alert("Prediction Saved", isPresented: $showingSaveAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your prediction has been saved successfully.")
        }
        .alert("Prediction Loaded", isPresented: $showingLoadAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your saved prediction has been loaded successfully.")
        }
    }
    
    private var gradeSection: some View {
        HStack(alignment: .top, spacing: 16) {
            GradeDisplay(
                title: isPredictMode ? "Predicted Grade" : "Calculated Grade",
                grade: effectiveAssignments.isEmpty ? "NA" : String(format: "%.3f", calculatedGrade),
                color: effectiveAssignments.isEmpty ? Color.gray : GradeColorHelper.color(for: calculatedGrade),
                isPredictMode: isPredictMode
            )
            
            VStack(spacing: 12) {
                PredictModeButton(isPredictMode: $isPredictMode) {
                    if !isPredictMode {
                        temporaryAssignments = []
                        modifiedAssignments = [:]
                    }
                }
                
                if isPredictMode {
                    PredictActionButtons(
                        hasSavedChanges: hasSavedChanges,
                        onLoad: {
                            let savedData = currentClassSavedData
                            temporaryAssignments = savedData.temporaryAssignments
                            modifiedAssignments = savedData.modifiedAssignments
                            showingLoadAlert = true
                        },
                        onSave: {
                            classSavedData[classGrade.name] = ClassPredictionData(
                                temporaryAssignments: temporaryAssignments,
                                modifiedAssignments: modifiedAssignments
                            )
                            showingSaveAlert = true
                        }
                    )
                } else {
                    GradeBreakdownButton { showingGradeBreakdown = true }
                }
            }
            .frame(width: (geometry.size.width - 48) / 2)
        }
        .padding(.horizontal)
    }
    
    private func resetFilters() {
        selectedCategory = "All Items"
        sortOption = .dueDateLatest
    }
    
    private func handleAssignmentSave(_ assignment: Assignment) {
        if let editingAssignment = editingAssignment {
            if temporaryAssignments.contains(where: { $0.id == editingAssignment.id }) {
                if let index = temporaryAssignments.firstIndex(where: { $0.id == editingAssignment.id }) {
                    temporaryAssignments[index] = assignment
                }
            } else {
                modifiedAssignments[editingAssignment.id] = assignment
            }
        } else {
            temporaryAssignments.append(assignment)
        }
        showingAssignmentEditor = false
        editingAssignment = nil
    }
}

// MARK: - Detail View Components

struct DetailHeader: View {
    let title: String
    let onDismiss: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        HStack {
            Button(action: onDismiss) {
                Image(systemName: "chevron.backward")
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                    .font(.system(size: 20))
                    .padding(.leading)
            }
            
            Spacer()
            
            Text(title)
                .font(.headline)
                .bold()
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            
            Spacer()
                .frame(width: 44)
        }
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background(colorScheme == .dark ? Color.black : Color(.systemGray6))
        .zIndex(2)
    }
}

struct GradeDisplay: View {
    let title: String
    let grade: String
    let color: Color
    let isPredictMode: Bool
    
    var body: some View {
        VStack {
            Text(title)
                .font(isPredictMode ? .headline : .footnote)
                .fontWeight(.regular)
                .foregroundColor(.white)
            
            Text(grade)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 112)
        .background(color)
        .cornerRadius(12)
    }
}

struct PredictModeButton: View {
    @Binding var isPredictMode: Bool
    let onToggle: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button(action: {
            isPredictMode.toggle()
            onToggle()
        }) {
            Text("Predict")
                .font(.headline)
                .foregroundColor(isPredictMode ? (colorScheme == .dark ? .black : .white) : .primary)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(isPredictMode ? (colorScheme == .dark ? .white : AppConstants.primaryColor) : Color(.systemGray5))
                .cornerRadius(12)
        }
    }
}

struct PredictActionButtons: View {
    let hasSavedChanges: Bool
    let onLoad: () -> Void
    let onSave: () -> Void
    
    var body: some View {
        if hasSavedChanges {
            HStack(spacing: 8) {
                ActionButton(title: "Load", action: onLoad)
                ActionButton(title: "Save", action: onSave)
            }
        } else {
            ActionButton(title: "Save", action: onSave)
        }
    }
}

struct GradeBreakdownButton: View {
    let action: () -> Void
    
    var body: some View {
        ActionButton(title: "Grade Breakdown", action: action)
    }
}

struct ActionButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(.systemGray5))
                .cornerRadius(12)
        }
    }
}

// MARK: - Models

struct ClassGrade: Equatable {
    let name: String
    let percent: Int?
    
    var color: Color {
        guard let percent = percent else { return .gray }
        return GradeColorHelper.color(for: Double(percent))
    }
}

struct Assignment: Identifiable {
    let id: UUID
    let title: String
    let category: String
    let score: Int
    let total: Int
    let dueDate: Date
    
    var percentage: Double {
        guard total > 0 else { return 0.0 }
        return (Double(score) / Double(total)) * 100.0
    }
    
    var gradeColor: Color {
        GradeColorHelper.color(for: percentage)
    }
    
    init(id: UUID = UUID(), title: String, category: String, score: Int, total: Int, dueDate: Date) {
        self.id = id
        self.title = title
        self.category = category
        self.score = score
        self.total = total
        self.dueDate = dueDate
    }
}

struct ClassPredictionData {
    var temporaryAssignments: [Assignment] = []
    var modifiedAssignments: [UUID: Assignment] = [:]
}

enum SortOption: CaseIterable {
    case dueDateEarliest
    case dueDateLatest
    case gradeAscending
    case gradeDescending
    case nameAtoZ
    case nameZtoA
}

// MARK: - Services

class GradesService {
    func calculateGrade(from assignments: [Assignment], for className: String) -> Double {
        guard !assignments.isEmpty else { return 0.0 }
        
        let grouped = Dictionary(grouping: assignments, by: { $0.category })
        
        var totalWeightedPercentage: Double = 0
        var totalWeights: Double = 0
        
        for (category, groupAssignments) in grouped {
            let totalScore = groupAssignments.reduce(0) { $0 + $1.score }
            let totalPossible = groupAssignments.reduce(0) { $0 + $1.total }
            guard totalPossible > 0 else { continue }
            
            let percentage = Double(totalScore) / Double(totalPossible)
            let weight = getCategoryWeight(for: category, in: className) / 100.0
            
            totalWeightedPercentage += percentage * weight
            totalWeights += weight
        }
        
        guard totalWeights > 0 else { return 0.0 }
        return totalWeightedPercentage / totalWeights * 100.0
    }
    
    func getCategoryWeight(for category: String, in className: String) -> Double {
        CategoryWeights.weights[className]?[category] ?? 10.0
    }
    
    func getAssignments(for classGrade: ClassGrade) -> [Assignment] {
        AssignmentGenerator.generateAssignments(for: classGrade.name)
    }
}

// MARK: - Constants & Helpers

struct AppConstants {
    static let primaryColor = Color(hex: "#004b87")
}

struct GradeColorHelper {
    static func color(for percentage: Double) -> Color {
        switch percentage {
        case 90...: return Color(hex: "#004b87")
        case 80..<90: return Color(hex: "#3A73A3")
        case 70..<80: return Color(hex: "#749BBF")
        case 60..<70: return Color(hex: "#FFA500")
        default: return Color(hex: "#DC143C")
        }
    }
}

struct CategoryWeights {
    static let weights: [String: [String: Double]] = [
        "English 2 Honors": [
            "Essay": 30.0,
            "Quiz": 20.0,
            "Project": 25.0,
            "Test": 15.0,
            "Presentation": 10.0
        ],
        "Band": [
            "Quiz": 20.0,
            "Assignment": 30.0,
            "Performance": 40.0,
            "Project": 10.0
        ],
        "Chemistry": [
            "Test": 50.0,
            "Quiz": 20.0,
            "Assignment": 20.0,
            "Lab": 10.0
        ],
        "Algebra 2": [
            "Homework": 20.0,
            "Quiz": 25.0,
            "Test": 35.0,
            "Project": 20.0
        ],
        "World History": [
            "Essay": 25.0,
            "Quiz": 20.0,
            "Assignment": 20.0,
            "Test": 25.0,
            "Presentation": 10.0
        ],
        "PE": [
            "Activity Log": 30.0,
            "Participation": 20.0,
            "Fitness Test": 30.0,
            "Reflection": 20.0
        ],
        "Spanish 2": [
            "Quiz": 25.0,
            "Homework": 20.0,
            "Test": 35.0,
            "Oral Presentation": 20.0
        ],
        "Digital Design": [
            "Project": 50.0,
            "Assignment": 30.0,
            "Quiz": 20.0
        ]
    ]
}

struct MockData {
    static let grades: [ClassGrade] = [
        ClassGrade(name: "English 2 Honors", percent: 104),
        ClassGrade(name: "Algebra 2", percent: 87),
        ClassGrade(name: "World History", percent: 76),
        ClassGrade(name: "Chemistry", percent: 65),
        ClassGrade(name: "PE", percent: nil),
        ClassGrade(name: "Spanish 2", percent: 59),
        ClassGrade(name: "Digital Design", percent: 82),
        ClassGrade(name: "Band", percent: 91)
    ]
}

// MARK: - Assignment Section

struct AssignmentSection: View {
    let assignments: [Assignment]
    let originalAssignments: [Assignment]
    @Binding var selectedCategory: String
    @Binding var sortOption: SortOption
    @Binding var isPredictMode: Bool
    @Binding var temporaryAssignments: [Assignment]
    @Binding var modifiedAssignments: [UUID: Assignment]
    @Binding var showingAssignmentEditor: Bool
    @Binding var editingAssignment: Assignment?
    
    @Environment(\.colorScheme) private var colorScheme
    
    private var categories: [String] {
        Array(Set(assignments.map { $0.category })).sorted()
    }
    
    private var sortOptionDisplayName: String {
        switch sortOption {
        case .dueDateLatest: return "Latest First"
        case .dueDateEarliest: return "Earliest First"
        case .gradeDescending: return "Grade Descending"
        case .gradeAscending: return "Grade Ascending"
        case .nameAtoZ: return "A to Z"
        case .nameZtoA: return "Z to A"
        }
    }
    
    private var filteredAndSortedAssignments: [Assignment] {
        let filtered = assignments.filter {
            selectedCategory == "All Items" || $0.category == selectedCategory
        }
        
        return filtered.sorted { first, second in
            switch sortOption {
            case .dueDateEarliest: return first.dueDate < second.dueDate
            case .dueDateLatest: return first.dueDate > second.dueDate
            case .gradeAscending: return first.percentage < second.percentage
            case .gradeDescending: return first.percentage > second.percentage
            case .nameAtoZ: return first.title < second.title
            case .nameZtoA: return first.title > second.title
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if assignments.isEmpty {
                EmptyAssignmentsView()
            } else {
                VStack(spacing: 12) {
                    FilterAndSortControls(
                        selectedCategory: $selectedCategory,
                        sortOption: $sortOption,
                        categories: categories,
                        sortOptionDisplayName: sortOptionDisplayName
                    )
                    
                    LazyVStack(spacing: 8) {
                        if isPredictMode {
                            AddItemButton {
                                editingAssignment = nil
                                showingAssignmentEditor = true
                            }
                        }
                        
                        ForEach(filteredAndSortedAssignments) { assignment in
                            AssignmentRow(
                                assignment: assignment,
                                isTemporary: temporaryAssignments.contains { $0.id == assignment.id },
                                isModified: modifiedAssignments[assignment.id] != nil && !temporaryAssignments.contains { $0.id == assignment.id },
                                isPredictMode: isPredictMode,
                                onTap: {
                                    if isPredictMode {
                                        editingAssignment = assignment
                                        showingAssignmentEditor = true
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.bottom, 20)
    }
}

struct EmptyAssignmentsView: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.text")
                .font(.system(size: 32))
                .foregroundColor(.secondary)
            
            Text("No assignments available.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Assignments will appear here once they're added to your gradebook.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal)
    }
}

struct FilterAndSortControls: View {
    @Binding var selectedCategory: String
    @Binding var sortOption: SortOption
    let categories: [String]
    let sortOptionDisplayName: String
    
    var body: some View {
        HStack {
            CategoryPicker(selectedCategory: $selectedCategory, categories: categories)
            Spacer()
            SortPicker(sortOption: $sortOption, displayName: sortOptionDisplayName)
        }
        .padding(.horizontal)
    }
}

struct CategoryPicker: View {
    @Binding var selectedCategory: String
    let categories: [String]
    
    var body: some View {
        Menu {
            Button("All Items") { selectedCategory = "All Items" }
            ForEach(categories, id: \.self) { category in
                Button(category) { selectedCategory = category }
            }
        } label: {
            HStack {
                Text(selectedCategory)
                    .font(.system(size: 16))
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            .cornerRadius(8)
        }
    }
}

struct SortPicker: View {
    @Binding var sortOption: SortOption
    let displayName: String
    
    var body: some View {
        Menu {
            Button("Date Due (Latest to Earliest)") { sortOption = .dueDateLatest }
            Button("Date Due (Earliest to Latest)") { sortOption = .dueDateEarliest }
            Button("Grade (Descending)") { sortOption = .gradeDescending }
            Button("Grade (Ascending)") { sortOption = .gradeAscending }
            Button("Assignment (A to Z)") { sortOption = .nameAtoZ }
            Button("Assignment (Z to A)") { sortOption = .nameZtoA }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.arrow.down")
                Text(displayName)
            }
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            .cornerRadius(8)
        }
    }
}

struct AddItemButton: View {
    let action: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button(action: action) {
            Text("Add Item +")
                .font(.subheadline)
                .bold()
                .foregroundColor(colorScheme == .dark ? .white : .black)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(colorScheme == .dark ? Color(.secondarySystemBackground) : Color(.systemBackground))
                .cornerRadius(12)
        }
        .padding(.horizontal)
    }
}

// MARK: - Assignment Row

struct AssignmentRow: View {
    let assignment: Assignment
    let isTemporary: Bool
    let isModified: Bool
    let isPredictMode: Bool
    let onTap: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(assignment.title)
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(.primary)
                        
                        if isTemporary {
                            StatusBadge(text: "Temporary Item", color: AppConstants.primaryColor, textColor: .white)
                        } else if isModified {
                            StatusBadge(text: "Edited", color: .white, textColor: .black)
                        }
                    }
                    
                    Text("\(assignment.dueDate, formatter: dateFormatter) | \(assignment.category)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                GradeBox(assignment: assignment)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(colorScheme == .dark ? Color(.secondarySystemBackground) : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isTemporary ? .white : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatusBadge: View {
    let text: String
    let color: Color
    let textColor: Color
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .bold()
            .foregroundColor(textColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color)
            .cornerRadius(4)
    }
}

struct GradeBox: View {
    let assignment: Assignment
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("\(assignment.score)/\(assignment.total)")
                .font(.callout)
                .bold()
                .foregroundColor(.white)
            
            Text("\(assignment.percentage, specifier: "%.1f")%")
                .font(.caption)
                .foregroundColor(.white)
                .bold()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(assignment.gradeColor)
        .cornerRadius(8)
    }
}

// MARK: - Assignment Editor

struct AssignmentEditorView: View {
    var assignment: Assignment?
    var selectedCategory: String
    var originalAssignments: [Assignment]
    var onSave: (Assignment) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title: String = ""
    @State private var category: String = ""
    @State private var score: String = ""
    @State private var total: String = ""
    @State private var dueDate: Date = Date()
    
    private var availableCategories: [String] {
        Array(Set(originalAssignments.map { $0.category })).sorted()
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    if assignment == nil {
                        TextField("Title", text: $title)
                    } else {
                        HStack {
                            Text("Title")
                            Spacer()
                            Text(title)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Picker("Category", selection: $category) {
                        ForEach(availableCategories, id: \.self) {
                            Text($0)
                        }
                    }
                    
                    TextField("Score", text: $score)
                        .keyboardType(.numberPad)
                    
                    TextField("Total", text: $total)
                        .keyboardType(.numberPad)
                    
                    HStack {
                        Text("Due Date")
                        Spacer()
                        Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(assignment == nil ? "New Assignment" : "Edit Assignment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveAssignment() }
                }
            }
        }
        .onAppear { setupInitialValues() }
    }
    
    private func setupInitialValues() {
        if let assignment = assignment {
            title = assignment.title
            category = assignment.category
            score = "\(assignment.score)"
            total = "\(assignment.total)"
            dueDate = assignment.dueDate
        } else {
            category = selectedCategory == "All Items" ? "" : selectedCategory
        }
    }
    
    private func saveAssignment() {
        guard let s = Int(score),
              let t = Int(total),
              !title.isEmpty,
              !category.isEmpty else { return }
        
        let newAssignment = Assignment(
            id: assignment?.id ?? UUID(),
            title: title,
            category: category,
            score: s,
            total: t,
            dueDate: dueDate
        )
        onSave(newAssignment)
        dismiss()
    }
}

// MARK: - Grade Breakdown View

struct GradeBreakdownView: View {
    let classGrade: ClassGrade
    let assignments: [Assignment]
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var expandedCategories: Set<String> = []
    @State private var selectedAssignment: Assignment? = nil
    @State private var showAssignmentSheet = false
    
    private let gradesService = GradesService()
    
    private var categoryData: [CategoryData] {
        let categories = Dictionary(grouping: assignments) { $0.category }
        return categories.map { category, assignments in
            let totalScore = assignments.reduce(0) { $0 + $1.score }
            let totalPossible = assignments.reduce(0) { $0 + $1.total }
            let percentage = totalPossible > 0 ? (Double(totalScore) / Double(totalPossible)) * 100.0 : 0.0
            
            return CategoryData(
                name: category,
                percentage: percentage,
                weight: gradesService.getCategoryWeight(for: category, in: classGrade.name),
                assignmentCount: assignments.count
            )
        }.sorted { $0.weight > $1.weight }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Grade Breakdown")
                        .font(.title2)
                        .bold()
                        .padding(.top)
                    
                    categoryDetails
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAssignmentSheet) {
                if let assignment = selectedAssignment {
                    ReadOnlyAssignmentView(assignment: assignment)
                }
            }
        }
    }
    
    private var categoryDetails: some View {
        VStack(spacing: 12) {
            ForEach(Array(categoryData.enumerated()), id: \.offset) { index, category in
                CategoryCard(
                    category: category,
                    assignments: assignments.filter { $0.category == category.name },
                    isExpanded: expandedCategories.contains(category.name),
                    onToggleExpanded: { toggleCategory(category.name) },
                    onSelectAssignment: { assignment in
                        selectedAssignment = assignment
                        showAssignmentSheet = true
                    }
                )
            }
        }
    }
    
    private func toggleCategory(_ categoryName: String) {
        if expandedCategories.contains(categoryName) {
            expandedCategories.remove(categoryName)
        } else {
            expandedCategories.insert(categoryName)
        }
    }
}

struct CategoryData {
    let name: String
    let percentage: Double
    let weight: Double
    let assignmentCount: Int
}

struct CategoryCard: View {
    let category: CategoryData
    let assignments: [Assignment]
    let isExpanded: Bool
    let onToggleExpanded: () -> Void
    let onSelectAssignment: (Assignment) -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            CategoryHeader(
                category: category,
                isExpanded: isExpanded,
                onToggle: onToggleExpanded
            )
            
            if isExpanded {
                CategoryLineGraphView(
                    assignments: assignments.filter { $0.total > 0 },
                    onSelectAssignment: onSelectAssignment
                )
                .frame(height: 200)
                .padding(.horizontal, 30)
                .padding(.bottom, 32)
            }
        }
    }
}

struct CategoryHeader: View {
    let category: CategoryData
    let isExpanded: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Circle()
                .fill(GradeColorHelper.color(for: category.percentage))
                .frame(width: 16, height: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.subheadline)
                    .bold()
                Text("\(category.assignmentCount) \(category.assignmentCount == 1 ? "Item" : "Items")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(category.percentage, specifier: "%.1f")%")
                    .font(.subheadline)
                    .bold()
                Text("\(category.weight, specifier: "%.0f")% of Grade")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 5)
            }
            
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .foregroundColor(.secondary)
                .padding(.leading, 4)
                .transition(.opacity.combined(with: .scale))
                .animation(.easeInOut(duration: 0.25), value: isExpanded)
        }
        .padding(.horizontal)
        .onTapGesture { onToggle() }
    }
}

struct ReadOnlyAssignmentView: View {
    let assignment: Assignment
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Assignment Details")) {
                    DetailRow(label: "Title", value: assignment.title)
                    DetailRow(label: "Category", value: assignment.category)
                    DetailRow(label: "Score", value: "\(assignment.score)/\(assignment.total)")
                    DetailRow(label: "Percentage", value: String(format: "%.1f%%", assignment.percentage))
                    DetailRow(label: "Due Date", value: assignment.dueDate.formatted(date: .abbreviated, time: .omitted))
                }
            }
            .navigationTitle("Assignment Info")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        Text("\(label): \(value)")
            .font(.headline)
            .foregroundColor(.primary)
    }
}

// MARK: - Category Line Graph

struct CategoryLineGraphView: View {
    let assignments: [Assignment]
    let onSelectAssignment: (Assignment) -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        let sorted = assignments.sorted { $0.dueDate < $1.dueDate }
        
        guard let minDate = sorted.first?.dueDate,
              let maxDate = sorted.last?.dueDate else {
            return AnyView(
                Text("No data available")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .foregroundColor(.secondary)
            )
        }
        
        let maxGrade = max(100.0, (sorted.map { $0.percentage }.max() ?? 100.0) + 10.0)
        
        return AnyView(
            GeometryReader { geo in
                LineGraphContent(
                    assignments: sorted,
                    minDate: minDate,
                    maxDate: maxDate,
                    maxGrade: maxGrade,
                    geometry: geo,
                    colorScheme: colorScheme,
                    onSelectAssignment: onSelectAssignment
                )
            }
        )
    }
}

struct LineGraphContent: View {
    let assignments: [Assignment]
    let minDate: Date
    let maxDate: Date
    let maxGrade: Double
    let geometry: GeometryProxy
    let colorScheme: ColorScheme
    let onSelectAssignment: (Assignment) -> Void
    
    private let availableWidth: CGFloat
    private let leftMargin: CGFloat = 20
    private let graphWidth: CGFloat
    
    init(assignments: [Assignment], minDate: Date, maxDate: Date, maxGrade: Double, geometry: GeometryProxy, colorScheme: ColorScheme, onSelectAssignment: @escaping (Assignment) -> Void) {
        self.assignments = assignments
        self.minDate = minDate
        self.maxDate = maxDate
        self.maxGrade = maxGrade
        self.geometry = geometry
        self.colorScheme = colorScheme
        self.onSelectAssignment = onSelectAssignment
        
        self.availableWidth = geometry.size.width - 30
        self.graphWidth = availableWidth - leftMargin - 15
    }
    
    private var points: [(x: CGFloat, y: CGFloat, assignment: Assignment)] {
        assignments.map { assignment in
            let x = leftMargin + CGFloat(assignment.dueDate.timeIntervalSince(minDate) / max(1, maxDate.timeIntervalSince(minDate))) * graphWidth
            let y = (1.0 - CGFloat(assignment.percentage / maxGrade)) * geometry.size.height
            return (x, y, assignment)
        }
    }
    
    var body: some View {
        ZStack {
            GridLines(maxGrade: maxGrade, availableWidth: availableWidth, geometry: geometry)
            
            if assignments.count == 1 {
                SinglePointLine(point: points[0], availableWidth: availableWidth)
            } else {
                MultiPointLine(points: points, colorScheme: colorScheme)
            }
            
            DataPoints(points: points, onSelectAssignment: onSelectAssignment, colorScheme: colorScheme)
            
            Axes(availableWidth: availableWidth, geometry: geometry)
            
            DateLabels(minDate: minDate, maxDate: maxDate, leftMargin: leftMargin, graphWidth: graphWidth, geometry: geometry)
        }
        .padding(.leading, 30)
    }
}

struct GridLines: View {
    let maxGrade: Double
    let availableWidth: CGFloat
    let geometry: GeometryProxy
    
    var body: some View {
        ForEach(Array(stride(from: 10, through: Int(maxGrade), by: 10)), id: \.self) { tick in
            let y = (1.0 - CGFloat(Double(tick) / maxGrade)) * geometry.size.height
            
            Path { path in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: availableWidth, y: y))
            }
            .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5, 3]))
            
            Text("\(tick)%")
                .font(.caption2)
                .foregroundColor(.secondary)
                .position(x: -20, y: y)
        }
    }
}

struct SinglePointLine: View {
    let point: (x: CGFloat, y: CGFloat, assignment: Assignment)
    let availableWidth: CGFloat
    
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 20, y: point.y))
            path.addLine(to: CGPoint(x: availableWidth, y: point.y))
        }
        .stroke(Color.gray, lineWidth: 2)
    }
}

struct MultiPointLine: View {
    let points: [(x: CGFloat, y: CGFloat, assignment: Assignment)]
    let colorScheme: ColorScheme
    
    var body: some View {
        Path { path in
            if let first = points.first {
                path.move(to: CGPoint(x: first.x, y: first.y))
                for point in points.dropFirst() {
                    path.addLine(to: CGPoint(x: point.x, y: point.y))
                }
            }
        }
        .stroke(colorScheme == .dark ? .white : .black, lineWidth: 2)
    }
}

struct DataPoints: View {
    let points: [(x: CGFloat, y: CGFloat, assignment: Assignment)]
    let onSelectAssignment: (Assignment) -> Void
    let colorScheme: ColorScheme
    
    var body: some View {
        ForEach(points, id: \.assignment.id) { point in
            Circle()
                .fill(point.assignment.gradeColor)
                .overlay(
                    Circle()
                        .stroke(colorScheme == .dark ? .white : .black, lineWidth: 1.5)
                )
                .frame(width: 12, height: 12)
                .position(x: point.x, y: point.y)
                .onTapGesture {
                    onSelectAssignment(point.assignment)
                }
        }
    }
}

struct Axes: View {
    let availableWidth: CGFloat
    let geometry: GeometryProxy
    
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: geometry.size.height))
            path.addLine(to: CGPoint(x: availableWidth, y: geometry.size.height)) // x-axis
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: geometry.size.height)) // y-axis
        }
        .stroke(Color.gray.opacity(0.5), lineWidth: 1.2)
        
        // X-axis reference lines
        ForEach(0..<5, id: \.self) { index in
            let x = 20 + CGFloat(index) * ((availableWidth - 20 - 15) / 4)
            Path { path in
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: geometry.size.height))
            }
            .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5, 3]))
        }
    }
}

struct DateLabels: View {
    let minDate: Date
    let maxDate: Date
    let leftMargin: CGFloat
    let graphWidth: CGFloat
    let geometry: GeometryProxy
    
    private var dateLabels: [String] {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        
        let timeInterval = maxDate.timeIntervalSince(minDate)
        let dates = [
            minDate,
            minDate.addingTimeInterval(timeInterval * 0.25),
            minDate.addingTimeInterval(timeInterval * 0.5),
            minDate.addingTimeInterval(timeInterval * 0.75),
            maxDate
        ]
        
        return dates.map { formatter.string(from: $0) }
    }
    
    var body: some View {
        ForEach(Array(dateLabels.enumerated()), id: \.offset) { index, dateLabel in
            let x = leftMargin + CGFloat(index) * (graphWidth / CGFloat(dateLabels.count - 1))
            
            Text(dateLabel)
                .font(.caption2)
                .foregroundColor(.secondary)
                .position(x: x, y: geometry.size.height + 15)
        }
    }
}

// MARK: - Assignment Generator

struct AssignmentGenerator {
    static func generateAssignments(for className: String) -> [Assignment] {
        let baseDate = Date()
        
        switch className {
        case "Band":
            return [
                Assignment(title: "Quiz", category: "Quiz", score: 18, total: 20, dueDate: baseDate.addingTimeInterval(-86400 * 2)),
                Assignment(title: "Quiz 2 - Rhythm Patterns", category: "Quiz", score: 19, total: 20, dueDate: baseDate.addingTimeInterval(-86400 * 4)),
                Assignment(title: "Practice Log Week 1", category: "Assignment", score: 45, total: 50, dueDate: baseDate.addingTimeInterval(-86400 * 12)),
                Assignment(title: "Solo Performance", category: "Performance", score: 85, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 18)),
                Assignment(title: "Music Analysis Essay", category: "Project", score: 78, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 24))
            ]
        case "Chemistry":
            return [
                Assignment(title: "Periodic Table Test", category: "Test", score: 68, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 4)),
                Assignment(title: "Balancing Equations Worksheet", category: "Assignment", score: 22, total: 30, dueDate: baseDate.addingTimeInterval(-86400 * 6)),
                Assignment(title: "Molarity Lab Report", category: "Lab", score: 45, total: 60, dueDate: baseDate.addingTimeInterval(-86400 * 8)),
                Assignment(title: "Atomic Structure Quiz", category: "Quiz", score: 17, total: 20, dueDate: baseDate.addingTimeInterval(-86400 * 10))
            ]
        case "English 2 Honors":
            return [
                Assignment(title: "Shakespeare Essay", category: "Essay", score: 95, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 2)),
                Assignment(title: "Vocabulary Quiz Ch. 1-3", category: "Quiz", score: 28, total: 30, dueDate: baseDate.addingTimeInterval(-86400 * 4)),
                Assignment(title: "Romeo and Juliet Analysis", category: "Project", score: 88, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 6)),
                Assignment(title: "Poetry Presentation", category: "Presentation", score: 98, total: 100, dueDate: baseDate.addingTimeInterval(-86400 * 10))
            ]
        // Add other cases as needed...
        default:
            return []
        }
    }
}

// MARK: - Color Extension

