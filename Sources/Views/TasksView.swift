import SwiftUI

enum TaskFilter: String, CaseIterable {
    case all = "全部"
    case pending = "待完成"
    case completed = "已完成"
    case overdue = "逾期"
    
    var displayName: String {
        return self.rawValue
    }
}

struct TasksView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTask = false
    @State private var selectedFilter: TaskFilter = .all
    
    var body: some View {
        if horizontalSizeClass == .regular {
            // iPad横屏模式
            iPadTasksView()
        } else {
            // iPhone/竖屏模式
            PhoneTasksView()
        }
    }
}

// iPad专用任务视图
struct iPadTasksView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTask = false
    @State private var selectedFilter: TaskFilter = .all
    @State private var selectedTask: Task?
    
    var body: some View {
        HStack(spacing: 0) {
            // 左侧面板
            VStack(spacing: 0) {
                // 成员选择器
                memberSelector
                    .padding()
                
                Divider()
                
                // 过滤器
                filterSection
                    .padding()
                
                Divider()
                
                // 任务列表
                tasksList
                    .padding(.horizontal)
                
                Spacer()
            }
            .frame(width: 400)
            .background(Color(.systemGray6))
            
            Divider()
            
            // 右侧详情面板
            if let task = selectedTask {
                TaskDetailView(task: task, member: selectedMember ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first!)
            } else {
                // 空状态
                VStack {
                    Image(systemName: "checklist")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    Text("选择一个任务查看详情")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
    
    private var memberSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选择成员")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                ForEach(familyBankManager.familyMembers) { member in
                    MemberCard(member: member, isSelected: selectedMember?.id == member.id || (selectedMember == nil && familyBankManager.currentMember?.id == member.id))
                        .onTapGesture {
                            selectedMember = member
                            selectedTask = nil
                        }
                }
            }
        }
    }
    
    private var filterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("筛选")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 8) {
                ForEach(TaskFilter.allCases, id: \.self) { filter in
                    TaskFilterChip(filter: filter, isSelected: selectedFilter == filter)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                }
            }
        }
    }
    
    private var tasksList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("任务列表")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let member = selectedMember ?? familyBankManager.currentMember {
                let filteredTasks = getFilteredTasks(for: member)
                
                if filteredTasks.isEmpty {
                    Text("暂无任务")
                        .foregroundColor(.secondary)
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(filteredTasks) { task in
                                TaskListItem(task: task, member: member, isSelected: selectedTask?.id == task.id)
                                    .onTapGesture {
                                        selectedTask = task
                                    }
                            }
                        }
                    }
                }
            }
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