import SwiftUI

struct TaskTemplatesView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingAddTemplate = false
    @State private var selectedCategory: TaskCategory? = nil
    @State private var searchText = ""
    @State private var showingBatchPublish = false
    
    var filteredTemplates: [TaskTemplate] {
        var templates = familyBankManager.getActiveTaskTemplates()
        
        if let category = selectedCategory {
            templates = templates.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            templates = templates.filter { 
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return templates
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // 搜索栏
                searchBar
                
                // 分类过滤器
                categoryFilter
                
                // 模版列表
                templatesList
            }
            .navigationTitle("任务模版")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("批量发布") {
                        showingBatchPublish = true
                    }
                    .disabled(filteredTemplates.isEmpty)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTemplate = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTemplate) {
                AddTaskTemplateView { template in
                    familyBankManager.addTaskTemplate(template)
                }
            }
            .sheet(isPresented: $showingBatchPublish) {
                BatchPublishView(templates: filteredTemplates)
            }
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索任务模版", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding(.horizontal)
    }
    
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // 全部类别
                CategoryChip(
                    category: nil,
                    isSelected: selectedCategory == nil,
                    title: "全部"
                ) {
                    selectedCategory = nil
                }
                
                // 各个类别
                ForEach(TaskCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        category: category,
                        isSelected: selectedCategory == category,
                        title: category.displayName
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var templatesList: some View {
        List {
            if filteredTemplates.isEmpty {
                Text("暂无任务模版")
                    .foregroundColor(.secondary)
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(filteredTemplates) { template in
                    TaskTemplateRow(template: template)
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let template = filteredTemplates[index]
                        familyBankManager.deleteTaskTemplate(template)
                    }
                }
            }
        }
        .listStyle(PlainListStyle())
    }
}

struct CategoryChip: View {
    let category: TaskCategory?
    let isSelected: Bool
    let title: String
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            if let category = category {
                Image(systemName: category.icon)
                    .font(.caption)
            }
            
            Text(title)
                .font(.subheadline)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isSelected ? Color.blue : Color(.systemGray5))
        .foregroundColor(isSelected ? .white : .primary)
        .cornerRadius(16)
        .onTapGesture {
            onTap()
        }
    }
}

struct TaskTemplateRow: View {
    let template: TaskTemplate
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingTemplateDetail = false
    @State private var showingPublishSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: template.category.icon)
                    .foregroundColor(Color(template.category.color))
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.title)
                        .font(.headline)
                    
                    HStack {
                        Text(template.type.displayName)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                        
                        Text(template.category.displayName)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(template.category.color).opacity(0.2))
                            .foregroundColor(Color(template.category.color))
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("+¥\(template.reward, specifier: "%.2f")")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                    
                    if template.penalty > 0 {
                        Text("-¥\(template.penalty, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Text(template.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Spacer()
                
                Button("发布任务") {
                    showingPublishSheet = true
                }
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(6)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .onTapGesture {
            showingTemplateDetail = true
        }
        .sheet(isPresented: $showingTemplateDetail) {
            TaskTemplateDetailView(template: template)
        }
        .sheet(isPresented: $showingPublishSheet) {
            PublishTaskView(template: template)
        }
    }
}

struct AddTaskTemplateView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var description = ""
    @State private var selectedType: TaskType = .daily
    @State private var selectedCategory: TaskCategory = .general
    @State private var reward = ""
    @State private var penalty = ""
    
    let onAdd: (TaskTemplate) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("模版信息")) {
                    TextField("任务标题", text: $title)
                    
                    TextField("任务描述", text: $description)
                    
                    Picker("任务类型", selection: $selectedType) {
                        ForEach(TaskType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                    
                    Picker("任务类别", selection: $selectedCategory) {
                        ForEach(TaskCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section(header: Text("奖励与惩罚")) {
                    TextField("奖励金额", text: $reward)
                        .keyboardType(.decimalPad)
                    
                    TextField("惩罚金额（可选）", text: $penalty)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("添加任务模版")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        let template = TaskTemplate(
                            title: title,
                            description: description,
                            type: selectedType,
                            reward: Double(reward) ?? 0.0,
                            penalty: Double(penalty) ?? 0.0,
                            category: selectedCategory
                        )
                        onAdd(template)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(title.isEmpty || description.isEmpty)
                }
            }
        }
    }
}

struct TaskTemplateDetailView: View {
    let template: TaskTemplate
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    @State private var showingEditSheet = false
    @State private var showingPublishSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 模版标题和类别
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: template.category.icon)
                                .foregroundColor(Color(template.category.color))
                                .font(.title)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(template.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                HStack {
                                    Text(template.type.displayName)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.2))
                                        .foregroundColor(.blue)
                                        .cornerRadius(4)
                                    
                                    Text(template.category.displayName)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color(template.category.color).opacity(0.2))
                                        .foregroundColor(Color(template.category.color))
                                        .cornerRadius(4)
                                }
                            }
                            
                            Spacer()
                        }
                        
                        Text(template.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // 奖励和惩罚信息
                    HStack(spacing: 20) {
                        VStack(spacing: 8) {
                            Text("奖励")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("¥\(template.reward, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Text("惩罚")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("¥\(template.penalty, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.red)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // 创建时间
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.blue)
                            Text("创建时间")
                                .font(.subheadline)
                            Spacer()
                            Text(template.createdDate, style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // 操作按钮
                    HStack(spacing: 16) {
                        Button("编辑模版") {
                            showingEditSheet = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        
                        Button("发布任务") {
                            showingPublishSheet = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("模版详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingEditSheet) {
                EditTaskTemplateView(template: template) { updatedTemplate in
                    familyBankManager.updateTaskTemplate(updatedTemplate)
                }
            }
            .sheet(isPresented: $showingPublishSheet) {
                PublishTaskView(template: template)
            }
        }
    }
}

struct EditTaskTemplateView: View {
    let template: TaskTemplate
    @Environment(\.presentationMode) var presentationMode
    @State private var title: String
    @State private var description: String
    @State private var selectedType: TaskType
    @State private var selectedCategory: TaskCategory
    @State private var reward: String
    @State private var penalty: String
    
    let onUpdate: (TaskTemplate) -> Void
    
    init(template: TaskTemplate, onUpdate: @escaping (TaskTemplate) -> Void) {
        self.template = template
        self.onUpdate = onUpdate
        self._title = State(initialValue: template.title)
        self._description = State(initialValue: template.description)
        self._selectedType = State(initialValue: template.type)
        self._selectedCategory = State(initialValue: template.category)
        self._reward = State(initialValue: String(template.reward))
        self._penalty = State(initialValue: String(template.penalty))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("模版信息")) {
                    TextField("任务标题", text: $title)
                    
                    TextField("任务描述", text: $description)
                    
                    Picker("任务类型", selection: $selectedType) {
                        ForEach(TaskType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                    
                    Picker("任务类别", selection: $selectedCategory) {
                        ForEach(TaskCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section(header: Text("奖励与惩罚")) {
                    TextField("奖励金额", text: $reward)
                        .keyboardType(.decimalPad)
                    
                    TextField("惩罚金额（可选）", text: $penalty)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("编辑任务模版")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        var updatedTemplate = template
                        updatedTemplate.title = title
                        updatedTemplate.description = description
                        updatedTemplate.type = selectedType
                        updatedTemplate.category = selectedCategory
                        updatedTemplate.reward = Double(reward) ?? 0.0
                        updatedTemplate.penalty = Double(penalty) ?? 0.0
                        
                        onUpdate(updatedTemplate)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(title.isEmpty || description.isEmpty)
                }
            }
        }
    }
}

struct PublishTaskView: View {
    let template: TaskTemplate
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedMember: FamilyMember?
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("选择成员")) {
                    Picker("分配给", selection: $selectedMember) {
                        Text("选择成员").tag(nil as FamilyMember?)
                        ForEach(familyBankManager.familyMembers) { member in
                            Text(member.name).tag(member as FamilyMember?)
                        }
                    }
                }
                
                Section(header: Text("截止日期")) {
                    Toggle("设置截止日期", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("截止日期", selection: $dueDate, displayedComponents: .date)
                    }
                }
                
                Section(header: Text("任务信息")) {
                    HStack {
                        Text("标题")
                        Spacer()
                        Text(template.title)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("奖励")
                        Spacer()
                        Text("¥\(template.reward, specifier: "%.2f")")
                            .foregroundColor(.green)
                    }
                    
                    if template.penalty > 0 {
                        HStack {
                            Text("惩罚")
                            Spacer()
                            Text("¥\(template.penalty, specifier: "%.2f")")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("发布任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("发布") {
                        if let member = selectedMember {
                            familyBankManager.publishTaskFromTemplate(
                                template,
                                to: member,
                                dueDate: hasDueDate ? dueDate : nil
                            )
                        }
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(selectedMember == nil)
                }
            }
        }
    }
}

struct BatchPublishView: View {
    let templates: [TaskTemplate]
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedTemplates: Set<UUID> = []
    @State private var selectedMember: FamilyMember?
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    
    var body: some View {
        NavigationView {
            VStack {
                // 成员选择
                VStack(alignment: .leading, spacing: 8) {
                    Text("选择成员")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(familyBankManager.familyMembers) { member in
                                MemberSelectionCard(
                                    member: member,
                                    isSelected: selectedMember?.id == member.id
                                ) {
                                    selectedMember = member
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                
                // 截止日期设置
                VStack(alignment: .leading, spacing: 8) {
                    Text("截止日期")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack {
                        Toggle("设置截止日期", isOn: $hasDueDate)
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    
                    if hasDueDate {
                        DatePicker("截止日期", selection: $dueDate, displayedComponents: .date)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                
                // 模版选择
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("选择模版")
                            .font(.headline)
                        
                        Spacer()
                        
                        Button("全选") {
                            if selectedTemplates.count == templates.count {
                                selectedTemplates.removeAll()
                            } else {
                                selectedTemplates = Set(templates.map { $0.id })
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                    }
                    .padding(.horizontal)
                    
                    List {
                        ForEach(templates) { template in
                            TemplateSelectionRow(
                                template: template,
                                isSelected: selectedTemplates.contains(template.id)
                            ) {
                                if selectedTemplates.contains(template.id) {
                                    selectedTemplates.remove(template.id)
                                } else {
                                    selectedTemplates.insert(template.id)
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
                
                Spacer()
                
                // 发布按钮
                Button("发布 \(selectedTemplates.count) 个任务") {
                    if let member = selectedMember {
                        let selectedTemplateList = templates.filter { selectedTemplates.contains($0.id) }
                        familyBankManager.publishMultipleTasksFromTemplates(
                            selectedTemplateList,
                            to: member
                        )
                    }
                    presentationMode.wrappedValue.dismiss()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedMember != nil && !selectedTemplates.isEmpty ? Color.green : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(8)
                .padding()
                .disabled(selectedMember == nil || selectedTemplates.isEmpty)
            }
            .navigationTitle("批量发布任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct MemberSelectionCard: View {
    let member: FamilyMember
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.circle.fill")
                .font(.title)
                .foregroundColor(isSelected ? .white : .blue)
            
            Text(member.name)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .primary)
        }
        .frame(width: 80, height: 80)
        .background(isSelected ? Color.blue : Color(.systemGray6))
        .cornerRadius(12)
        .onTapGesture {
            onTap()
        }
    }
}

struct TemplateSelectionRow: View {
    let template: TaskTemplate
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSelected ? .blue : .gray)
                .onTapGesture {
                    onTap()
                }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(template.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack {
                    Text(template.type.displayName)
                        .font(.caption)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                    
                    Text(template.category.displayName)
                        .font(.caption)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color(template.category.color).opacity(0.2))
                        .foregroundColor(Color(template.category.color))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            Text("+¥\(template.reward, specifier: "%.2f")")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    TaskTemplatesView()
        .environmentObject(FamilyBankManager())
} 