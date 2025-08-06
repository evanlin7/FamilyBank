import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingAddMember = false
    @State private var showingEditMember = false
    @State private var selectedMember: FamilyMember?
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // 家庭成员管理
                Section(header: Text("家庭成员")) {
                    ForEach(familyBankManager.familyMembers) { member in
                        MemberSettingsRow(member: member) {
                            selectedMember = member
                            showingEditMember = true
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let member = familyBankManager.familyMembers[index]
                            familyBankManager.deleteMember(member)
                        }
                    }
                    
                    Button(action: { showingAddMember = true }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                                .foregroundColor(.blue)
                            Text("添加家庭成员")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // 应用设置
                Section(header: Text("应用设置")) {
                    NavigationLink(destination: AccountTypesSettingsView()) {
                        HStack {
                            Image(systemName: "creditcard")
                                .foregroundColor(.green)
                            Text("账户类型设置")
                        }
                    }
                    
                    NavigationLink(destination: TaskTypesSettingsView()) {
                        HStack {
                            Image(systemName: "checklist")
                                .foregroundColor(.orange)
                            Text("任务类型设置")
                        }
                    }
                    
                    NavigationLink(destination: TransactionCategoriesSettingsView()) {
                        HStack {
                            Image(systemName: "list.bullet")
                                .foregroundColor(.purple)
                            Text("交易类别设置")
                        }
                    }
                }
                
                // 数据管理
                Section(header: Text("数据管理")) {
                    Button(action: { exportData() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.blue)
                            Text("导出数据")
                                .foregroundColor(.blue)
                        }
                    }
                    
                    Button(action: { showingResetAlert = true }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                            Text("重置所有数据")
                                .foregroundColor(.red)
                        }
                    }
                }
                
                // 关于
                Section(header: Text("关于")) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "heart")
                            .foregroundColor(.red)
                        Text("家庭银行")
                        Spacer()
                        Text("财商训练应用")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddMember) {
                AddMemberView { member in
                    familyBankManager.addMember(member)
                }
            }
            .sheet(isPresented: $showingEditMember) {
                if let member = selectedMember {
                    EditMemberView(member: member) { updatedMember in
                        familyBankManager.updateMember(updatedMember)
                    }
                }
            }
            .alert("确认重置", isPresented: $showingResetAlert) {
                Button("取消", role: .cancel) { }
                Button("重置", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("这将删除所有数据并恢复到默认设置。此操作不可撤销。")
            }
        }
    }
    
    private func exportData() {
        // TODO: 实现数据导出功能
        print("导出数据功能待实现")
    }
    
    private func resetAllData() {
        // 清除所有数据并重新初始化
        UserDefaults.standard.removeObject(forKey: "FamilyMembers")
        familyBankManager.familyMembers.removeAll()
        // 重新初始化默认数据
        familyBankManager.setupDefaultFamily()
    }
}

struct MemberSettingsRow: View {
    let member: FamilyMember
    let onEdit: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: member.avatar)
                .foregroundColor(.blue)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.headline)
                
                Text("\(member.age)岁 · \(member.role.displayName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddMemberView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var age = ""
    @State private var selectedRole: FamilyRole = .child
    
    let onAdd: (FamilyMember) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("姓名", text: $name)
                    
                    TextField("年龄", text: $age)
                        .keyboardType(.numberPad)
                    
                    Picker("角色", selection: $selectedRole) {
                        ForEach(FamilyRole.allCases, id: \.self) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                }
            }
            .navigationTitle("添加成员")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        if let ageInt = Int(age), !name.isEmpty {
                            let member = FamilyMember(name: name, age: ageInt, role: selectedRole)
                            onAdd(member)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(name.isEmpty || age.isEmpty)
                }
            }
        }
    }
}

struct EditMemberView: View {
    let member: FamilyMember
    @Environment(\.presentationMode) var presentationMode
    @State private var name: String
    @State private var age: String
    @State private var selectedRole: FamilyRole
    
    let onSave: (FamilyMember) -> Void
    
    init(member: FamilyMember, onSave: @escaping (FamilyMember) -> Void) {
        self.member = member
        self.onSave = onSave
        self._name = State(initialValue: member.name)
        self._age = State(initialValue: String(member.age))
        self._selectedRole = State(initialValue: member.role)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("姓名", text: $name)
                    
                    TextField("年龄", text: $age)
                        .keyboardType(.numberPad)
                    
                    Picker("角色", selection: $selectedRole) {
                        ForEach(FamilyRole.allCases, id: \.self) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                }
            }
            .navigationTitle("编辑成员")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        if let ageInt = Int(age), !name.isEmpty {
                            var updatedMember = member
                            updatedMember.name = name
                            updatedMember.age = ageInt
                            updatedMember.role = selectedRole
                            onSave(updatedMember)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(name.isEmpty || age.isEmpty)
                }
            }
        }
    }
}

struct AccountTypesSettingsView: View {
    var body: some View {
        List {
            ForEach(AccountType.allCases, id: \.self) { type in
                HStack {
                    Image(systemName: type.icon)
                        .foregroundColor(Color(type.color))
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(type.displayName)
                            .font(.headline)
                        
                        Text("账户类型")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("账户类型")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TaskTypesSettingsView: View {
    var body: some View {
        List {
            ForEach(TaskType.allCases, id: \.self) { type in
                HStack {
                    Image(systemName: type.icon)
                        .foregroundColor(.orange)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(type.displayName)
                            .font(.headline)
                        
                        Text("任务类型")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("任务类型")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TransactionCategoriesSettingsView: View {
    var body: some View {
        List {
            Section(header: Text("收入类别")) {
                ForEach([TransactionCategory.salary, .bonus, .allowance, .gift, .reward], id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(.green)
                            .font(.title2)
                        
                        Text(category.displayName)
                            .font(.headline)
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
            
            Section(header: Text("支出类别")) {
                ForEach([TransactionCategory.food, .clothing, .entertainment, .education, .transportation, .shopping, .penalty], id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(.red)
                            .font(.title2)
                        
                        Text(category.displayName)
                            .font(.headline)
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
            
            Section(header: Text("转账类别")) {
                ForEach([TransactionCategory.transfer, .investment, .saving], id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(.blue)
                            .font(.title2)
                        
                        Text(category.displayName)
                            .font(.headline)
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("交易类别")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environmentObject(FamilyBankManager())
} 