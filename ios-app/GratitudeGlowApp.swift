import SwiftUI
import RevenueCat

@main
struct GratitudeGlowApp: App {
    @StateObject private var journalManager = JournalManager()
    @StateObject private var subscriptionManager = SubscriptionManager()
    
    init() {
        Purchases.configure(withAPIKey: "YOUR_REVENUECAT_API_KEY")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(journalManager)
                .environmentObject(subscriptionManager)
                .onAppear {
                    subscriptionManager.checkSubscriptionStatus()
                }
        }
    }
}

// MARK: - Models
struct JournalEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var text: String
    var mood: MoodType
    var affirmationIDs: [UUID]
}

enum MoodType: String, Codable, CaseIterable {
    case happy, grateful, calm, peaceful, anxious, sad, neutral
    
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .grateful: return "🙏"
        case .calm: return "😌"
        case .peaceful: return "✨"
        case .anxious: return "😰"
        case .sad: return "😢"
        case .neutral: return "😐"
        }
    }
    
    var color: String {
        switch self {
        case .happy: return "#FFD700"
        case .grateful: return "#FFB6C1"
        case .calm: return "#E6E6FA"
        case .peaceful: return "#87CEEB"
        case .anxious: return "#FFA07A"
        case .sad: return "#B0C4DE"
        case .neutral: return "#D3D3D3"
        }
    }
}

struct Affirmation: Identifiable, Codable {
    var id: UUID = UUID()
    var text: String
    var category: AffirmationCategory
    var isPremium: Bool
    
    static let library: [Affirmation] = [
        // Free affirmations
        Affirmation(text: "I am worthy of love and respect", category: .selfLove, isPremium: false),
        Affirmation(text: "Today is full of possibilities", category: .positivity, isPremium: false),
        Affirmation(text: "I am grateful for this moment", category: .gratitude, isPremium: false),
        Affirmation(text: "I am enough exactly as I am", category: .selfLove, isPremium: false),
        Affirmation(text: "I choose peace over worry", category: .calm, isPremium: false),
        
        // Premium affirmations (sample)
        Affirmation(text: "I attract abundance and prosperity", category: .success, isPremium: true),
        Affirmation(text: "My body is healthy and strong", category: .health, isPremium: true),
        Affirmation(text: "I am creating the life of my dreams", category: .success, isPremium: true),
        Affirmation(text: "I release what no longer serves me", category: .healing, isPremium: true),
        Affirmation(text: "I trust the timing of my life", category: .faith, isPremium: true)
    ]
}

enum AffirmationCategory: String, Codable, CaseIterable {
    case selfLove = "Self-Love"
    case positivity = "Positivity"
    case gratitude = "Gratitude"
    case calm = "Calm"
    case success = "Success"
    case health = "Health"
    case healing = "Healing"
    case faith = "Faith"
}

// MARK: - Journal Manager
@MainActor
class JournalManager: ObservableObject {
    @Published var entries: [JournalEntry] = []
    @Published var todayEntry: JournalEntry?
    @Published var streak: Int = 0
    
    init() {
        loadEntries()
        calculateStreak()
    }
    
    func addEntry(_ entry: JournalEntry) {
        entries.append(entry)
        saveEntries()
        calculateStreak()
    }
    
    func updateEntry(_ entry: JournalEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            saveEntries()
        }
    }
    
    func getTodayEntry() -> JournalEntry? {
        let calendar = Calendar.current
        return entries.first { calendar.isDateInToday($0.date) }
    }
    
    private func calculateStreak() {
        let calendar = Calendar.current
        var currentStreak = 0
        var checkDate = Date()
        
        while true {
            let hasEntry = entries.contains { calendar.isDate($0.date, inSameDayAs: checkDate) }
            if hasEntry {
                currentStreak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break
            }
        }
        
        streak = currentStreak
    }
    
    func getMoodDistribution() -> [MoodType: Int] {
        Dictionary(grouping: entries, by: { $0.mood })
            .mapValues { $0.count }
    }
    
    private func saveEntries() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: "journalEntries")
        }
    }
    
    private func loadEntries() {
        if let data = UserDefaults.standard.data(forKey: "journalEntries"),
           let decoded = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            entries = decoded.sorted { $0.date > $1.date }
        }
    }
}

// MARK: - Views
struct ContentView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.fill") }
            AffirmationsView()
                .tabItem { Label("Affirmations", systemImage: "heart.fill") }
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
        }
        .accentColor(Color(hex: "#FFB6C1"))
    }
}

struct TodayView: View {
    @EnvironmentObject var journalManager: JournalManager
    @State private var gratitudeText = ""
    @State private var selectedMood: MoodType = .grateful
    
    var todayAffirmation: Affirmation {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        let freeAffirmations = Affirmation.library.filter { !$0.isPremium }
        return freeAffirmations[dayOfYear % freeAffirmations.count]
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Daily Affirmation Card
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40))
                            .foregroundColor(Color(hex: "#FFD700"))
                        
                        Text(todayAffirmation.text)
                            .font(.title3)
                            .fontWeight(.medium)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        Text("Today's Affirmation")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#FFB6C1").opacity(0.3), Color(hex: "#E6E6FA").opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(20)
                    
                    // Gratitude Entry
                    VStack(alignment: .leading, spacing: 12) {
                        Text("What are you grateful for today?")
                            .font(.headline)
                        
                        TextEditor(text: $gratitudeText)
                            .frame(height: 120)
                            .padding(8)
                            .background(Color(UIColor.secondarySystemBackground))
                            .cornerRadius(8)
                        
                        // Mood Selector
                        HStack {
                            Text("How do you feel?")
                                .font(.subheadline)
                            Spacer()
                            ForEach(MoodType.allCases.prefix(5), id: \.self) { mood in
                                Button {
                                    selectedMood = mood
                                } label: {
                                    Text(mood.emoji)
                                        .font(.title2)
                                        .padding(8)
                                        .background(selectedMood == mood ? Color(hex: mood.color).opacity(0.3) : Color.clear)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        
                        Button {
                            saveEntry()
                        } label: {
                            Text("Save")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "#FFB6C1"))
                                .cornerRadius(12)
                        }
                        .disabled(gratitudeText.isEmpty)
                    }
                    .padding()
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 5)
                }
                .padding()
            }
            .navigationTitle("GratitudeGlow")
            .background(Color(hex: "#FFF8DC").ignoresSafeArea())
        }
    }
    
    private func saveEntry() {
        let entry = JournalEntry(
            date: Date(),
            text: gratitudeText,
            mood: selectedMood,
            affirmationIDs: [todayAffirmation.id]
        )
        journalManager.addEntry(entry)
        gratitudeText = ""
    }
}

struct JournalView: View {
    @EnvironmentObject var journalManager: JournalManager
    
    var body: some View {
        NavigationStack {
            List(journalManager.entries) { entry in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(entry.mood.emoji)
                        Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    Text(entry.text)
                        .font(.body)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("Journal")
        }
    }
}

struct AffirmationsView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var selectedCategory: AffirmationCategory?
    
    var filteredAffirmations: [Affirmation] {
        let filtered = selectedCategory == nil ? Affirmation.library : Affirmation.library.filter { $0.category == selectedCategory }
        return filtered.filter { !$0.isPremium || subscriptionManager.hasPremium }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredAffirmations) { affirmation in
                VStack(alignment: .leading) {
                    Text(affirmation.text)
                        .font(.body)
                    Text(affirmation.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Affirmations")
        }
    }
}

struct StatsView: View {
    @EnvironmentObject var journalManager: JournalManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack {
                        Text("\(journalManager.streak)")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(Color(hex: "#FFD700"))
                        Text("Day Streak")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(16)
                    
                    VStack(alignment: .leading) {
                        Text("Total Entries: \(journalManager.entries.count)")
                        Text("This Week: \(entriesThisWeek())")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                }
                .padding()
            }
            .navigationTitle("Stats")
        }
    }
    
    private func entriesThisWeek() -> Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return journalManager.entries.filter { $0.date >= weekAgo }.count
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

@MainActor
class SubscriptionManager: ObservableObject {
    @Published var hasPremium: Bool = false
    func checkSubscriptionStatus() {
        // RevenueCat integration
    }
}
