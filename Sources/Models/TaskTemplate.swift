import Foundation

struct TaskTemplate: Identifiable, Codable {
    var id = UUID()
    var title: String
    var description: String
    var type: TaskType
    var reward: Double
    var penalty: Double
    var category: TaskCategory
    // 是否已发布到任务广场
    var isPublished: Bool = false
    // 是否为常规（可反复完成）任务；false 表示一次性任务
    var isRecurring: Bool = true
    var isActive: Bool
    var createdDate: Date
    
    init(title: String, description: String, type: TaskType, reward: Double = 0.0, penalty: Double = 0.0, category: TaskCategory = .general) {
        self.title = title
        self.description = description
        self.type = type
        self.reward = reward
        self.penalty = penalty
        self.category = category
        self.isPublished = false
        self.isRecurring = true
        self.isActive = true
        self.createdDate = Date()
    }
}

enum TaskCategory: String, CaseIterable, Codable {
    case general = "通用"
    case study = "学习"
    case housework = "家务"
    case exercise = "运动"
    case behavior = "行为"
    case finance = "理财"
    case social = "社交"
    case creative = "创意"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .general: return "star.circle.fill"
        case .study: return "book.circle.fill"
        case .housework: return "house.circle.fill"
        case .exercise: return "figure.walk.circle.fill"
        case .behavior: return "hand.raised.circle.fill"
        case .finance: return "dollarsign.circle.fill"
        case .social: return "person.2.circle.fill"
        case .creative: return "paintbrush.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .general: return "blue"
        case .study: return "green"
        case .housework: return "orange"
        case .exercise: return "red"
        case .behavior: return "purple"
        case .finance: return "yellow"
        case .social: return "pink"
        case .creative: return "indigo"
        }
    }
} 

struct EditableTaskCategory: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var icon: String
    var color: String
    var isEnabled: Bool
}