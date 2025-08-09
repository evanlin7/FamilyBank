import Foundation

struct FamilyMember: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var age: Int
    var role: FamilyRole
    var accounts: [Account]
    var tasks: [Task]
    // 旧版：系统图标名
    var avatar: String
    // 新增：真实头像照片数据（优先显示）
    var avatarData: Data?
    
    init(name: String, age: Int, role: FamilyRole) {
        self.name = name
        self.age = age
        self.role = role
        self.accounts = []
        self.tasks = []
        self.avatar = "person.circle.fill"
        self.avatarData = nil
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