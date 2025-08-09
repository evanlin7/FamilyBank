import Foundation

struct Account: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var type: AccountType
    var balance: Double
    var transactions: [Transaction]
    var goal: Double?
    var description: String
    
    init(name: String, type: AccountType, initialBalance: Double = 0.0, goal: Double? = nil, description: String = "") {
        self.name = name
        self.type = type
        self.balance = initialBalance
        self.transactions = []
        self.goal = goal
        self.description = description
    }
}

struct EditableAccountType: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var icon: String
    var color: String
    var isEnabled: Bool
}

enum AccountType: String, CaseIterable, Codable, Hashable {
    case salary = "工资账户"
    case bonus = "奖金账户"
    case welfare = "福利账户"
    case dreamFund = "梦想基金"
    case longTermFund = "长期基金"
    case emergencyFund = "应急基金"
    case spending = "消费账户"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .salary: return "dollarsign.circle.fill"
        case .bonus: return "star.circle.fill"
        case .welfare: return "gift.circle.fill"
        case .dreamFund: return "heart.circle.fill"
        case .longTermFund: return "chart.line.uptrend.xyaxis.circle.fill"
        case .emergencyFund: return "exclamationmark.shield.fill"
        case .spending: return "cart.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .salary: return "green"
        case .bonus: return "yellow"
        case .welfare: return "blue"
        case .dreamFund: return "pink"
        case .longTermFund: return "purple"
        case .emergencyFund: return "red"
        case .spending: return "orange"
        }
    }
} 