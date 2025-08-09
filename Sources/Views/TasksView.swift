import SwiftUI
import LocalAuthentication

enum TaskFilter: String, CaseIterable {
    case all = "全部"
    case pending = "待完成"
    case completed = "已完成"
    case overdue = "逾期"
    
    var displayName: String {
        return self.rawValue
    }
}

// 任务广场任务性质筛选
enum PlazaNatureFilter: String, CaseIterable {
    case all
    case recurring
    case oneTime
}

struct TasksView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTask = false
    @State private var showingTaskTemplates = false
    @State private var showingManageTemplates = false
    @State private var showingTemplateMenu = false
    @State private var selectedFilter: TaskFilter = .all
    @State private var showingPlazaAssigneeSheet = false
    @State private var selectedPlazaTemplate: TaskTemplate?
    // 完成提示
    @State private var showCompletionAlert = false
    @State private var completionAlertMessage: String = ""
    @State private var showAuthErrorAlert = false
    @State private var authErrorMessage: String = ""
    // 任务广场筛选
    @State private var plazaSelectedCategory: TaskCategory? = nil
    // 移除任务类型筛选，仅保留类别与性质
    @State private var plazaNatureFilter: PlazaNatureFilter = .all
    @State private var plazaSearchText: String = ""
    // 任务广场列数（1/2/3列，可切换）
    @State private var plazaColumnCount: Int = 1
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 任务广场（已发布的模板）
                taskPlaza
            }
            .padding()
        }
        .navigationTitle("任务广场")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingAddTask) {
            AddTaskView { task in
                if let member = selectedMember ?? familyBankManager.currentMember {
                    familyBankManager.addTask(task, to: member)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showingAddTask = true
                } label: {
                    Image(systemName: "plus")
                }
                Menu {
                    Button("选择模板创建任务") { showingTaskTemplates = true }
                    Button("发布/管理模板") { showingManageTemplates = true }
                } label: {
                    Image(systemName: "doc.text")
                }
            }
        }
        .sheet(isPresented: $showingTaskTemplates) {
            TaskTemplateSelectionView { template in
                if let member = selectedMember ?? familyBankManager.currentMember {
                    let task = Task(
                        title: template.title,
                        description: template.description,
                        type: template.type,
                        assignedTo: member.id,
                        reward: template.reward,
                        penalty: template.penalty,
                        dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date())
                    )
                    familyBankManager.addTask(task, to: member)
                    showingTaskTemplates = false
                }
            }
        }
        .sheet(isPresented: $showingManageTemplates) {
            NavigationView { TaskTemplatesView() }
                .environmentObject(familyBankManager)
        }
        .sheet(isPresented: $showingPlazaAssigneeSheet) {
            PlazaAssigneePickerSheet(members: familyBankManager.familyMembers, preselected: selectedMember) { member in
                if let template = selectedPlazaTemplate, let member = member {
                    authenticateUserForPayout { success in
                        if success {
                            familyBankManager.completeTemplateTask(template, by: member)
                            completionAlertMessage = "\(member.name) 完成了《\(template.title)》，奖励 +\(Int(template.reward))"
                            showCompletionAlert = true
                        } else {
                            authErrorMessage = "身份验证失败，未增加余额。"
                            showAuthErrorAlert = true
                        }
                    }
                }
                showingPlazaAssigneeSheet = false
                selectedPlazaTemplate = nil
            }
        }
        .alert("任务已完成", isPresented: $showCompletionAlert) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(completionAlertMessage)
        }
        .alert("需要身份验证", isPresented: $showAuthErrorAlert) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(authErrorMessage)
        }
    }
    
    // 任务广场：展示当前所有已发布且可执行的任务模板
    private var taskPlaza: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 筛选条
            plazaFilterBar
            
            let templates = getFilteredPlazaTemplates()
            if templates.isEmpty {
                Text("暂无可执行任务")
                    .foregroundColor(.secondary)
            } else {
                let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: max(1, min(3, plazaColumnCount)))
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(templates) { template in
                        PlazaTemplateRow(template: template) {
                            selectedPlazaTemplate = template
                            showingPlazaAssigneeSheet = true
                        }
                    }
                }
            }
        }
    }

    // 任务广场筛选条
    private var plazaFilterBar: some View {
        VStack(spacing: 8) {
            // 搜索框
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField("搜索任务标题/描述...", text: $plazaSearchText)
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(10)

            // 分类筛选
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    plazaChip(title: "全部分类", selected: plazaSelectedCategory == nil) { plazaSelectedCategory = nil }
                    ForEach(familyBankManager.enabledTaskCategories, id: \.self) { cat in
                        plazaChip(title: cat.displayName, selected: plazaSelectedCategory == cat) { plazaSelectedCategory = cat }
                    }
                }
                .padding(.horizontal, 2)
            }

            // 性质筛选 + 布局切换
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Divider().frame(height: 18)
                        plazaChip(title: "全部性质", selected: plazaNatureFilter == .all) { plazaNatureFilter = .all }
                        plazaChip(title: "常规", selected: plazaNatureFilter == .recurring) { plazaNatureFilter = .recurring }
                        plazaChip(title: "一次性", selected: plazaNatureFilter == .oneTime) { plazaNatureFilter = .oneTime }
                    }
                    .padding(.horizontal, 2)
                }
                Spacer(minLength: 8)
                HStack(spacing: 6) {
                    layoutButton(symbol: "list.bullet", selected: plazaColumnCount == 1) { plazaColumnCount = 1 }
                    layoutButton(symbol: "square.grid.2x2", selected: plazaColumnCount == 2) { plazaColumnCount = 2 }
                    layoutButton(symbol: "square.grid.3x2", selected: plazaColumnCount == 3) { plazaColumnCount = 3 }
                }
            }
        }
    }

    // 单个Chip
    private func plazaChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(selected ? Color.blue : Color(.systemGray5))
                .foregroundColor(selected ? .white : .primary)
                .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // 布局切换按钮
    private func layoutButton(symbol: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundColor(selected ? .white : .primary)
                .padding(8)
                .background(selected ? Color.blue : Color(.systemGray5))
                .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("切换布局")
    }

    // 计算筛选后的广场模板
    private func getFilteredPlazaTemplates() -> [TaskTemplate] {
        var items = familyBankManager.getTaskPlazaTemplates()
        if let cat = plazaSelectedCategory {
            items = items.filter { $0.category == cat }
        }
        // 不再按任务类型筛选
        switch plazaNatureFilter {
        case .all: break
        case .recurring: items = items.filter { $0.isRecurring }
        case .oneTime: items = items.filter { !$0.isRecurring }
        }
        if !plazaSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let q = plazaSearchText.lowercased()
            items = items.filter { $0.title.lowercased().contains(q) || $0.description.lowercased().contains(q) }
        }
        return items
    }
    
    // 生物认证（指纹/面容/设备密码）
    private func authenticateUserForPayout(completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        context.localizedCancelTitle = "取消"
        var error: NSError?
        let reason = "确认身份以完成任务并增加余额"
        // 优先使用生物识别，其次使用设备密码
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async { completion(success) }
            }
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, _ in
                DispatchQueue.main.async { completion(success) }
            }
        } else {
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    // 旧版“我的任务/任务列表”相关视图与逻辑已移除，页面仅展示任务广场
}

// 任务模板选择视图
struct TaskTemplateSelectionView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    
    let onTemplateSelected: (TaskTemplate) -> Void
    
    var body: some View {
        NavigationView {
            List {
                ForEach(familyBankManager.getActiveTaskTemplates()) { template in
                    TaskTemplateCard(template: template) {
                        onTemplateSelected(template)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("选择任务模板")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

// 任务模板卡片
struct TaskTemplateCard: View {
    let template: TaskTemplate
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(template.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    Text("\(Int(template.reward)) 积分")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(6)
                }
                
                Text(template.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Label(template.category.displayName, systemImage: template.category.icon)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(template.type.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 选择完成人员的弹窗
struct PlazaAssigneePickerSheet: View {
    let members: [FamilyMember]
    let preselected: FamilyMember?
    let onPicked: (FamilyMember?) -> Void
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedId: UUID?
    
    var body: some View {
        NavigationView {
            List {
                ForEach(members) { member in
                    HStack {
                        Text(member.name)
                        Spacer()
                        if selectedId == member.id || (selectedId == nil && preselected?.id == member.id) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedId = member.id
                    }
                }
            }
            .navigationTitle("选择完成人员")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        onPicked(nil)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("确定") {
                        let picked = members.first { $0.id == (selectedId ?? preselected?.id) }
                        onPicked(picked)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(members.isEmpty)
                }
            }
        }
    }
}

// 任务广场模板行
struct PlazaTemplateRow: View {
    let template: TaskTemplate
    let onSelect: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(template.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(template.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                Spacer()
                // 放大金额显示
                Text("+¥\(template.reward, specifier: "%.0f")")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            HStack(spacing: 8) {
                Image(systemName: template.category.icon)
                    .foregroundColor(Color(template.category.color))
                Text(template.category.displayName)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(template.category.color).opacity(0.15))
                    .cornerRadius(4)
                if template.isRecurring {
                    Text("常规")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.15))
                        .cornerRadius(4)
                } else {
                    Text("一次性")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(4)
                }
                if template.isPublished {
                    Text("已发布")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.15))
                        .cornerRadius(4)
                }
                Spacer()
                Button(action: onSelect) {
                    Text("去完成")
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// 任务列表项
struct TaskListItem: View {
    let task: Task
    let member: FamilyMember
    let isSelected: Bool
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(task.type.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("+¥\(task.reward, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.green)
                
                StatusBadge(status: task.status)
            }
        }
        .padding()
        .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}

// iPhone/竖屏模式任务视图
struct PhoneTasksView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTask = false
    @State private var selectedFilter: TaskFilter = .all
    
    var body: some View {
        NavigationView {
            VStack {
                // 成员选择器
                memberSelector
                
                if let member = selectedMember ?? familyBankManager.currentMember {
                    // 任务统计
                    taskStatsSection(for: member)
                    
                    // 过滤器
                    filterSection
                    
                    // 任务列表
                    tasksList(for: member)
                }
            }
            .navigationTitle("任务管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: TaskTemplatesView()) {
                        Image(systemName: "doc.text")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTask = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView { task in
                    if let member = selectedMember ?? familyBankManager.currentMember {
                        familyBankManager.addTask(task, to: member)
                    }
                }
            }
        }
    }
    
    private var memberSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(familyBankManager.familyMembers) { member in
                    MemberCard(member: member, isSelected: selectedMember?.id == member.id || (selectedMember == nil && familyBankManager.currentMember?.id == member.id))
                        .onTapGesture {
                            selectedMember = member
                        }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func taskStatsSection(for member: FamilyMember) -> some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("\(familyBankManager.getPendingTasks(for: member).count)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                Text("待完成")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                Text("\(familyBankManager.getCompletedTasks(for: member).count)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Text("已完成")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                let totalReward = member.tasks.filter { $0.status == .completed }.reduce(0) { $0 + $1.reward }
                Text("¥\(totalReward, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                Text("总奖励")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(TaskFilter.allCases, id: \.self) { filter in
                    TaskFilterChip(filter: filter, isSelected: selectedFilter == filter)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func tasksList(for member: FamilyMember) -> some View {
        let filteredTasks = getFilteredTasks(for: member)
        
        return ScrollView {
            LazyVStack(spacing: 12) {
                if filteredTasks.isEmpty {
                    Text("暂无任务")
                        .foregroundColor(.secondary)
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                } else {
                    ForEach(filteredTasks) { task in
                        TaskDetailRow(task: task, member: member)
                    }
                }
            }
            .padding()
        }
    }
    
    private func getFilteredTasks(for member: FamilyMember) -> [Task] {
        let tasks = member.tasks
        switch selectedFilter {
        case .all:
            return tasks
        case .pending:
            return tasks.filter { $0.status == .pending || $0.status == .inProgress }
        case .completed:
            return tasks.filter { $0.status == .completed }
        case .overdue:
            return tasks.filter { $0.status == .overdue }
        }
    }
}

struct TaskFilterChip: View {
    let filter: TaskFilter
    let isSelected: Bool
    
    var body: some View {
        Text(filter.displayName)
            .font(.subheadline)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
    }
}

struct TaskDetailRow: View {
    let task: Task
    let member: FamilyMember
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingTaskDetail = false
    @State private var isCompleting = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: task.type.icon)
                    .foregroundColor(Color(task.status.color))
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                    
                    Text(task.type.displayName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("+¥\(task.reward, specifier: "%.2f")")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                    
                    if task.penalty > 0 {
                        Text("-¥\(task.penalty, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Text(task.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                StatusBadge(status: task.status)
                
                Spacer()
                
                if let dueDate = task.dueDate {
                    Text("截止: \(dueDate, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if task.status == .pending || task.status == .inProgress {
                HStack {
                    Button("开始") {
                        var updatedTask = task
                        updatedTask.status = .inProgress
                        familyBankManager.updateTask(updatedTask, for: member)
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                    
                    Spacer()
                    
                    Button("完成") {
                        isCompleting = true
                        familyBankManager.completeTask(task, for: member)
                        
                        // 短暂延迟后重置状态，防止快速重复点击
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            isCompleting = false
                        }
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(isCompleting ? Color.gray : Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                    .disabled(isCompleting)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .onTapGesture {
            showingTaskDetail = true
        }
        .sheet(isPresented: $showingTaskDetail) {
            TaskDetailView(task: task, member: member)
        }
    }
}

struct StatusBadge: View {
    let status: TaskStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(status.color))
            .foregroundColor(.white)
            .cornerRadius(8)
    }
}

struct AddTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var description = ""
    @State private var selectedType: TaskType = .daily
    @State private var selectedMember: FamilyMember?
    @State private var reward = ""
    @State private var penalty = ""
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    let onAdd: (Task) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("任务信息")) {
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
                    
                    Picker("分配给", selection: $selectedMember) {
                        Text("选择成员").tag(nil as FamilyMember?)
                        ForEach(familyBankManager.familyMembers) { member in
                            Text(member.name).tag(member as FamilyMember?)
                        }
                    }
                }
                
                Section(header: Text("奖励与惩罚")) {
                    TextField("奖励金额", text: $reward)
                        .keyboardType(.decimalPad)
                    
                    TextField("惩罚金额（可选）", text: $penalty)
                        .keyboardType(.decimalPad)
                }
                
                Section(header: Text("截止日期")) {
                    Toggle("设置截止日期", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("截止日期", selection: $dueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("添加任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        let task = Task(
                            title: title,
                            description: description,
                            type: selectedType,
                            assignedTo: selectedMember?.id ?? familyBankManager.familyMembers.first?.id ?? UUID(),
                            reward: Double(reward) ?? 0.0,
                            penalty: Double(penalty) ?? 0.0,
                            dueDate: hasDueDate ? dueDate : nil
                        )
                        onAdd(task)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(title.isEmpty || selectedMember == nil)
                }
            }
        }
    }
}

struct TaskDetailView: View {
    let task: Task
    let member: FamilyMember
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    @State private var isCompleting = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 任务标题和状态
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: task.type.icon)
                                .foregroundColor(Color(task.status.color))
                                .font(.title)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(task.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(task.type.displayName)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            StatusBadge(status: task.status)
                        }
                        
                        Text(task.description)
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
                            Text("¥\(task.reward, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Text("惩罚")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("¥\(task.penalty, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.red)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // 时间信息
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.blue)
                            Text("创建时间")
                                .font(.subheadline)
                            Spacer()
                            Text(task.createdDate, style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        if let dueDate = task.dueDate {
                            HStack {
                                Image(systemName: "clock")
                                    .foregroundColor(.orange)
                                Text("截止时间")
                                    .font(.subheadline)
                                Spacer()
                                Text(dueDate, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let completedDate = task.completedDate {
                            HStack {
                                Image(systemName: "checkmark.circle")
                                    .foregroundColor(.green)
                                Text("完成时间")
                                    .font(.subheadline)
                                Spacer()
                                Text(completedDate, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // 操作按钮
                    if task.status == .pending || task.status == .inProgress {
                        HStack(spacing: 16) {
                            Button("开始任务") {
                                var updatedTask = task
                                updatedTask.status = .inProgress
                                familyBankManager.updateTask(updatedTask, for: member)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            
                            Button("完成任务") {
                                isCompleting = true
                                familyBankManager.completeTask(task, for: member)
                                
                                // 短暂延迟后重置状态，防止快速重复点击
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    isCompleting = false
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isCompleting ? Color.gray : Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .disabled(isCompleting)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("任务详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TasksView()
        .environmentObject(FamilyBankManager())
} 
 