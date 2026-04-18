import Foundation
import Combine

class FrostTrackViewModel: ObservableObject {

    // MARK: - Published

    @Published var sessions: [IceSession] = []
    @Published var goals: [IceGoal] = []
    @Published var records: [IceRecord] = []
    @Published var templates: [TrainingTemplate] = []
    /// When set, Statistics tab uses only sessions with this venue type
    @Published var statsVenueFilter: IceVenueType?

    // MARK: - Stats context (filtered)

    private func sessionsForStats() -> [IceSession] {
        guard let v = statsVenueFilter else { return sessions }
        return sessions.filter { $0.venueType == v }
    }

    // MARK: - Computed — sessions (all)

    var totalSessions: Int { sessions.count }

    var totalMinutes: Int {
        sessions.reduce(0) { $0 + $1.duration }
    }

    var totalElements: Int {
        sessions.flatMap(\.elements).count
    }

    var successRate: Double {
        successRate(for: sessions.flatMap(\.elements))
    }

    var todayMinutes: Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return sessions
            .filter { cal.isDate($0.date, inSameDayAs: today) }
            .reduce(0) { $0 + $1.duration }
    }

    var todayProgress: Double {
        let dailyGoal = 60
        return min(Double(todayMinutes) / Double(dailyGoal), 1.0)
    }

    var recentSessions: [IceSession] {
        Array(sessions.sorted { $0.date > $1.date }.prefix(10))
    }

    /// Sessions in the current week (uses locale week-of-year interval)
    var sessionsThisWeekCount: Int {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .weekOfYear, for: Date()) else { return 0 }
        return sessions.filter { $0.date >= interval.start && $0.date < interval.end }.count
    }

    /// Active goals, soonest deadline first
    var activeGoalsSorted: [IceGoal] {
        goals
            .filter { !$0.isCompleted }
            .sorted {
                ($0.targetDate ?? .distantFuture) < ($1.targetDate ?? .distantFuture)
            }
    }

    var overallSuccessRate: Double { successRate }

    // MARK: - Statistics tab (filtered)

    var statsTotalSessions: Int { sessionsForStats().count }

    var statsTotalMinutes: Int {
        sessionsForStats().reduce(0) { $0 + $1.duration }
    }

    var statsTotalElements: Int {
        sessionsForStats().flatMap(\.elements).count
    }

    var statsSuccessRate: Double {
        successRate(for: sessionsForStats().flatMap(\.elements))
    }

    // MARK: - Weekly activity

    struct WeeklyActivity: Identifiable {
        let day: String
        let minutes: Int
        var id: String { day }
    }

    var weeklyActivity: [WeeklyActivity] {
        weeklyActivity(sessions: sessions)
    }

    var weeklyActivityStats: [WeeklyActivity] {
        weeklyActivity(sessions: sessionsForStats())
    }

    private func weeklyActivity(sessions: [IceSession]) -> [WeeklyActivity] {
        let cal = Calendar.current
        let today = Date()
        let days = (0..<7).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }.reversed()
        let fmt = DateFormatter()
        fmt.dateFormat = "E"
        fmt.locale = Locale(identifier: "en_US")

        return days.map { date in
            let mins = sessions
                .filter { cal.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.duration }
            return WeeklyActivity(day: fmt.string(from: date), minutes: mins)
        }
    }

    // MARK: - Top elements

    struct TopElement: Identifiable {
        let name: String
        let successRate: Double
        var id: String { name }
    }

    var topElements: [TopElement] {
        topElements(from: sessions.flatMap(\.elements))
    }

    var topElementsStats: [TopElement] {
        topElements(from: sessionsForStats().flatMap(\.elements))
    }

    private func topElements(from elements: [IceElement]) -> [TopElement] {
        let grouped = Dictionary(grouping: elements, by: \.name)
        return grouped.map { name, elems in
            let att = elems.reduce(0) { $0 + $1.attempts }
            let suc = elems.reduce(0) { $0 + $1.successful }
            let rate = att > 0 ? Double(suc) / Double(att) * 100 : 0
            return TopElement(name: name, successRate: rate)
        }
        .sorted { $0.successRate > $1.successRate }
        .prefix(5)
        .map { $0 }
    }

    // MARK: - Difficulty stats

    struct DifficultyStat: Identifiable {
        let difficulty: ElementDifficulty
        let successRate: Double
        var id: String { difficulty.rawValue }
    }

    var difficultyStats: [DifficultyStat] {
        difficultyStats(from: sessions.flatMap(\.elements))
    }

    var difficultyStatsFiltered: [DifficultyStat] {
        difficultyStats(from: sessionsForStats().flatMap(\.elements))
    }

    private func difficultyStats(from elements: [IceElement]) -> [DifficultyStat] {
        ElementDifficulty.allCases.compactMap { diff in
            let elems = elements.filter { $0.difficulty == diff }
            let att = elems.reduce(0) { $0 + $1.attempts }
            let suc = elems.reduce(0) { $0 + $1.successful }
            let rate = att > 0 ? Double(suc) / Double(att) * 100 : 0
            guard rate > 0 else { return nil }
            return DifficultyStat(difficulty: diff, successRate: rate)
        }
    }

    private func successRate(for elements: [IceElement]) -> Double {
        guard !elements.isEmpty else { return 0 }
        let attempts = elements.reduce(0) { $0 + $1.attempts }
        let successful = elements.reduce(0) { $0 + $1.successful }
        guard attempts > 0 else { return 0 }
        return Double(successful) / Double(attempts) * 100
    }

    // MARK: - Month comparison (uses stats filter)

    struct MonthStats {
        let label: String
        let sessions: Int
        let minutes: Int
        let successRate: Double
    }

    var monthOverMonthComparison: (current: MonthStats, previous: MonthStats) {
        let cal = Calendar.current
        let now = Date()
        let currentStart = cal.date(from: cal.dateComponents([.year, .month], from: now)) ?? now
        let nextMonthStart = cal.date(byAdding: .month, value: 1, to: currentStart) ?? now
        let prevMonthStart = cal.date(byAdding: .month, value: -1, to: currentStart) ?? now

        let pool = sessionsForStats()

        let curSessions = pool.filter { $0.date >= currentStart && $0.date < nextMonthStart }
        let prevSessions = pool.filter { $0.date >= prevMonthStart && $0.date < currentStart }

        let curFmt = DateFormatter()
        curFmt.dateFormat = "LLLL yyyy"
        curFmt.locale = Locale(identifier: "en_US")
        let prevFmt = DateFormatter()
        prevFmt.dateFormat = "LLLL yyyy"
        prevFmt.locale = Locale(identifier: "en_US")

        return (
            MonthStats(
                label: curFmt.string(from: currentStart),
                sessions: curSessions.count,
                minutes: curSessions.reduce(0) { $0 + $1.duration },
                successRate: successRate(for: curSessions.flatMap(\.elements))
            ),
            MonthStats(
                label: prevFmt.string(from: prevMonthStart),
                sessions: prevSessions.count,
                minutes: prevSessions.reduce(0) { $0 + $1.duration },
                successRate: successRate(for: prevSessions.flatMap(\.elements))
            )
        )
    }

    // MARK: - Heatmap (last 35 days, stats filter)

    struct HeatmapDay: Identifiable {
        let date: Date
        let minutes: Int
        var id: String {
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd"
            return f.string(from: date)
        }
    }

    /// 35 days, oldest first (grid fills left-to-right, top-to-bottom)
    var heatmapLast35Days: [HeatmapDay] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let pool = sessionsForStats()
        var byDay: [String: Int] = [:]
        let keyFmt = DateFormatter()
        keyFmt.dateFormat = "yyyy-MM-dd"

        for s in pool {
            let key = keyFmt.string(from: cal.startOfDay(for: s.date))
            byDay[key, default: 0] += s.duration
        }

        return (0..<35).compactMap { offset -> HeatmapDay? in
            guard let d = cal.date(byAdding: .day, value: -34 + offset, to: today) else { return nil }
            let key = keyFmt.string(from: d)
            return HeatmapDay(date: d, minutes: byDay[key] ?? 0)
        }
    }

    var heatmapMaxMinutes: Int {
        max(heatmapLast35Days.map(\.minutes).max() ?? 0, 1)
    }

    // MARK: - Element names & history

    var uniqueElementNames: [String] {
        let names = Set(sessions.flatMap(\.elements).map(\.name).filter { !$0.isEmpty })
        return names.sorted()
    }

    struct ElementHistoryPoint: Identifiable {
        let date: Date
        let successRate: Double
        let attempts: Int
        let sessionId: UUID
        let elementId: UUID
        var id: String { "\(sessionId.uuidString)-\(elementId.uuidString)" }
    }

    func historyPoints(forElementName name: String) -> [ElementHistoryPoint] {
        sessions
            .filter { $0.elements.contains { $0.name == name } }
            .sorted { $0.date < $1.date }
            .flatMap { session in
                session.elements
                    .filter { $0.name == name }
                    .map { el in
                        ElementHistoryPoint(
                            date: session.date,
                            successRate: el.successPercentage,
                            attempts: el.attempts,
                            sessionId: session.id,
                            elementId: el.id
                        )
                    }
            }
    }

    // MARK: - Templates

    func addTemplate(name: String, sportType: SportType, elements: [IceElement]) {
        let cloned = elements.map { cloneElementForTemplate($0) }
        let t = TrainingTemplate(
            id: UUID(),
            name: name,
            sportType: sportType,
            elements: cloned,
            createdAt: Date()
        )
        templates.append(t)
        saveToUserDefaults()
    }

    func deleteTemplate(_ template: TrainingTemplate) {
        templates.removeAll { $0.id == template.id }
        saveToUserDefaults()
    }

    /// Fresh element IDs for a new session
    func elementsFromTemplate(_ template: TrainingTemplate) -> [IceElement] {
        template.elements.map { el in
            IceElement(
                id: UUID(),
                name: el.name,
                type: el.type,
                difficulty: el.difficulty,
                successRate: el.successRate,
                attempts: el.attempts,
                successful: el.successful,
                notes: el.notes,
                isFavorite: el.isFavorite,
                jumpType: el.jumpType
            )
        }
    }

    private func cloneElementForTemplate(_ el: IceElement) -> IceElement {
        IceElement(
            id: UUID(),
            name: el.name,
            type: el.type,
            difficulty: el.difficulty,
            successRate: el.successRate,
            attempts: el.attempts,
            successful: el.successful,
            notes: el.notes,
            isFavorite: el.isFavorite,
            jumpType: el.jumpType
        )
    }

    // MARK: - CRUD — sessions

    func addSession(_ session: IceSession) {
        sessions.append(session)
        checkRecords(from: session)
        checkGoals()
        saveToUserDefaults()
    }

    func updateSession(_ session: IceSession) {
        if let idx = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[idx] = session
            saveToUserDefaults()
        }
    }

    func deleteSession(_ session: IceSession) {
        sessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    func toggleFavoriteSession(_ session: IceSession) {
        if let idx = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[idx].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    // MARK: - CRUD — goals

    func addGoal(_ goal: IceGoal) {
        goals.append(goal)
        saveToUserDefaults()
    }

    func deleteGoal(_ goal: IceGoal) {
        goals.removeAll { $0.id == goal.id }
        saveToUserDefaults()
    }

    func completeGoal(_ goal: IceGoal) {
        if let idx = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[idx].isCompleted = true
            saveToUserDefaults()
        }
    }

    // MARK: - CRUD — records

    func addRecord(_ record: IceRecord) {
        records.append(record)
        saveToUserDefaults()
    }

    func deleteRecord(_ record: IceRecord) {
        records.removeAll { $0.id == record.id }
        saveToUserDefaults()
    }

    // MARK: - Auto-checks

    private func checkRecords(from session: IceSession) {
        for element in session.elements where element.successPercentage >= 90 {
            let exists = records.contains {
                $0.elementName == element.name && $0.difficulty == element.difficulty
            }
            if !exists {
                let record = IceRecord(
                    id: UUID(),
                    elementName: element.name,
                    difficulty: element.difficulty,
                    achievedDate: session.date,
                    notes: "Outstanding result!"
                )
                records.append(record)
            }
        }
        saveToUserDefaults()
    }

    private func checkGoals() {
        let allElements = sessions.flatMap(\.elements)
        for i in goals.indices where !goals[i].isCompleted {
            if let target = goals[i].targetElement,
               let diff = goals[i].targetDifficulty {
                let hit = allElements.contains {
                    $0.name == target && $0.difficulty == diff && $0.successPercentage >= 80
                }
                if hit { goals[i].isCompleted = true }
            }
        }
        saveToUserDefaults()
    }

    // MARK: - Persistence

    private let sessionsKey = "frosttrack_sessions"
    private let goalsKey = "frosttrack_goals"
    private let recordsKey = "frosttrack_records"
    private let templatesKey = "frosttrack_templates"

    func saveToUserDefaults() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: sessionsKey)
        }
        if let data = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(data, forKey: goalsKey)
        }
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: recordsKey)
        }
        if let data = try? JSONEncoder().encode(templates) {
            UserDefaults.standard.set(data, forKey: templatesKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([IceSession].self, from: data) {
            sessions = decoded
        }
        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([IceGoal].self, from: data) {
            goals = decoded
        }
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([IceRecord].self, from: data) {
            records = decoded
        }
        if let data = UserDefaults.standard.data(forKey: templatesKey),
           let decoded = try? JSONDecoder().decode([TrainingTemplate].self, from: data) {
            templates = decoded
        }
        if sessions.isEmpty { loadDemoData() }
    }

    // MARK: - Demo data

    private func loadDemoData() {
        let el1 = IceElement(
            id: UUID(), name: "Axel", type: .jump, difficulty: .double,
            successRate: 0, attempts: 10, successful: 7, notes: nil, isFavorite: true,
            jumpType: .axel
        )
        let el2 = IceElement(
            id: UUID(), name: "Biellmann Spin", type: .spin, difficulty: .triple,
            successRate: 0, attempts: 8, successful: 5, notes: nil, isFavorite: false,
            jumpType: nil
        )
        let session = IceSession(
            id: UUID(),
            date: Date().addingTimeInterval(-86400),
            sportType: .figureSkating,
            duration: 90, intensity: 4,
            moodBefore: 4, moodAfter: 5,
            elements: [el1, el2],
            notes: "Great training session",
            isFavorite: true,
            createdAt: Date(),
            venueType: .indoor,
            rinkName: "Main Arena"
        )
        sessions = [session]

        let goal = IceGoal(
            id: UUID(),
            title: "Master Triple Axel",
            description: "Achieve consistent triple axel performance",
            targetDate: Date().addingTimeInterval(86400 * 90),
            targetElement: "Axel",
            targetDifficulty: .triple,
            isCompleted: false,
            createdAt: Date()
        )
        goals = [goal]

        let record = IceRecord(
            id: UUID(),
            elementName: "Axel",
            difficulty: .double,
            achievedDate: Date().addingTimeInterval(-86400 * 5),
            notes: "First clean double axel!"
        )
        records = [record]

        let demoTemplate = TrainingTemplate(
            id: UUID(),
            name: "Jump focus",
            sportType: .figureSkating,
            elements: [
                IceElement(
                    id: UUID(), name: "Lutz", type: .jump, difficulty: .double,
                    successRate: 0, attempts: 0, successful: 0, notes: nil, isFavorite: false,
                    jumpType: .lutz
                )
            ],
            createdAt: Date()
        )
        templates = [demoTemplate]
        saveToUserDefaults()
    }
}
