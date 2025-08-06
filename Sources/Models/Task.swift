import Foundation

struct Task: Identifiable, Codable {
    var id = UUID()
    var title: String
    var description: String
    var type: TaskType
    var status: TaskStatus
    var assignedTo: UUID
    var reward: Double
    var penalty: Double
    var dueDate: Date?
    var completedDate: Date?
    var createdDate: Date
    
    init(title: String, description: String, type: TaskType, assignedTo: UUID, reward: Double = 0.0, penalty: Double = 0.0, dueDate: Date? = nil) {
        self.title = title
        self.description = description
        self.type = type
        self.status = .pending
        self.assignedTo = assignedTo
        self.reward = reward
        self.penalty = penalty
        self.dueDate = dueDate
        self.createdDate = Date()
    }
}

enum TaskType: String, CaseIterable, Codable {
    case daily = "日常任务"
    case weekly = "周任务"
    case monthly = "月任务"
    case special = "特殊任务"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .daily: return "sun.max.circle.fill"
        case .weekly: return "calendar.circle.fill"
        case .monthly: return "calendar.badge.clock"
        case .special: return "star.circle.fill"
        }
    }
}

enum TaskStatus: String, CaseIterable, Codable {
    case pending = "待完成"
    case inProgress = "进行中"
    case completed = "已完成"
    case overdue = "逾期"
    case cancelled = "已取消"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: String {
        switch self {
        case .pending: return "orange"
        case .inProgress: return "blue"
        case .completed: return "green"
        case .overdue: return "red"
        case .cancelled: return "gray"
        }
    }
} 