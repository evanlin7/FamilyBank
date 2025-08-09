import Foundation

struct Transaction: Identifiable, Codable, Hashable {
    var id = UUID()
    var amount: Double
    var type: TransactionType
    var category: TransactionCategory
    var description: String
    var date: Date
    var fromAccount: String?
    var toAccount: String?
    var memberId: UUID
    
    init(amount: Double, type: TransactionType, category: TransactionCategory, description: String, memberId: UUID, fromAccount: String? = nil, toAccount: String? = nil) {
        self.amount = amount
        self.type = type
        self.category = category
        self.description = description
        self.date = Date()
        self.memberId = memberId
        self.fromAccount = fromAccount
        self.toAccount = toAccount
    }
}

enum TransactionType: String, CaseIterable, Codable, Hashable {
    case income = "收入"
    case expense = "支出"
    case transfer = "转账"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .income: return "plus.circle.fill"
        case .expense: return "minus.circle.fill"
        case .transfer: return "arrow.left.arrow.right.circle.fill"
        }
    }
}

enum TransactionCategory: String, CaseIterable, Codable, Hashable {
    // 收入类别
    case salary = "工资"
    case bonus = "奖金"
    case allowance = "零花钱"
    case gift = "礼物"
    case reward = "奖励"
    
    // 支出类别
    case food = "餐饮"
    case clothing = "服装"
    case entertainment = "娱乐"
    case education = "教育"
    case transportation = "交通"
    case shopping = "购物"
    case penalty = "罚款"
    
    // 转账类别
    case transfer = "转账"
    case investment = "投资"
    case saving = "储蓄"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .salary: return "dollarsign.circle"
        case .bonus: return "star.circle"
        case .allowance: return "hand.raised.circle"
        case .gift: return "gift.circle"
        case .reward: return "medal.circle"
        case .food: return "fork.knife.circle"
        case .clothing: return "tshirt.circle"
        case .entertainment: return "gamecontroller.circle"
        case .education: return "book.circle"
        case .transportation: return "car.circle"
        case .shopping: return "cart.circle"
        case .penalty: return "exclamationmark.triangle.circle"
        case .transfer: return "arrow.left.arrow.right.circle"
        case .investment: return "chart.line.uptrend.xyaxis.circle"
        case .saving: return "banknote.circle"
        }
    }
} 

struct EditableTransactionCategory: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var icon: String
    var color: String
    var isEnabled: Bool
}