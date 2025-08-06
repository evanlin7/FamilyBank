import Foundation

struct FamilyMember: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var age: Int
    var role: FamilyRole
    var accounts: [Account]
    var tasks: [Task]
    var avatar: String
    
    init(name: String, age: Int, role: FamilyRole) {
        self.name = name
        self.age = age
        self.role = role
        self.accounts = []
        self.tasks = []
        self.avatar = "person.circle.fill"
    }
    
    // 实现Hashable协议
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: FamilyMember, rhs: FamilyMember) -> Bool {
        lhs.id == rhs.id
    }
}

enum FamilyRole: String, CaseIterable, Codable {
    case parent = "家长"
    case child = "孩子"
    
    var displayName: String {
        return self.rawValue
    }
} 