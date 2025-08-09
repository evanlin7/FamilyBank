import Foundation
import SwiftUI

class FamilyBankManager: ObservableObject {
    @Published var familyMembers: [FamilyMember] = []
    @Published var currentMember: FamilyMember?
    @Published var selectedTab: Int = 0
    @Published var taskTemplates: [TaskTemplate] = []
    // 应用设置：可编辑的账户类型/任务类别/交易类别
    @Published var accountTypeSettings: [EditableAccountType] = []
    @Published var taskCategorySettings: [EditableTaskCategory] = []
    @Published var transactionCategorySettings: [EditableTransactionCategory] = []
    
    private let userDefaults = UserDefaults.standard
    private let cloud = CloudSyncService()
    private let familyMembersKey = "FamilyMembers"
    private let taskTemplatesKey = "TaskTemplates"
    private let accountTypeSettingsKey = "AccountTypeSettings"
    private let taskCategorySettingsKey = "TaskCategorySettings"
    private let transactionCategorySettingsKey = "TransactionCategorySettings"
    
    init() {
        loadData()
        loadEditableSettings()
        // 确保currentMember不为nil
        if currentMember == nil && !familyMembers.isEmpty {
            currentMember = familyMembers.first
        }
        // 启动时尝试拉取最新云端数据（仅启用云同步时）
        if CloudSyncConfig.isEnabled {
            syncFromCloudIfNewer()
        }
    }
    
    // MARK: - 数据持久化
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(familyMembers) {
            userDefaults.set(encoded, forKey: familyMembersKey)
        }
        if let encoded = try? JSONEncoder().encode(taskTemplates) {
            userDefaults.set(encoded, forKey: taskTemplatesKey)
        }
        saveEditableSettings()
        saveToCloud()
    }
    
    private func loadData() {
        if let data = userDefaults.data(forKey: familyMembersKey),
           let decoded = try? JSONDecoder().decode([FamilyMember].self, from: data) {
            familyMembers = decoded
        }
        if let data = userDefaults.data(forKey: taskTemplatesKey),
           let decoded = try? JSONDecoder().decode([TaskTemplate].self, from: data) {
            taskTemplates = decoded
        }
    }

    // MARK: - 可编辑设置 持久化
    private func loadEditableSettings() {
        if let data = userDefaults.data(forKey: accountTypeSettingsKey),
           let decoded = try? JSONDecoder().decode([EditableAccountType].self, from: data) {
            accountTypeSettings = decoded
        }
        if let data = userDefaults.data(forKey: taskCategorySettingsKey),
           let decoded = try? JSONDecoder().decode([EditableTaskCategory].self, from: data) {
            taskCategorySettings = decoded
        }
        if let data = userDefaults.data(forKey: transactionCategorySettingsKey),
           let decoded = try? JSONDecoder().decode([EditableTransactionCategory].self, from: data) {
            transactionCategorySettings = decoded
        }
        // 默认初始化（首装或被清空时）
        if accountTypeSettings.isEmpty {
            accountTypeSettings = AccountType.allCases.map { EditableAccountType(name: $0.displayName, icon: $0.icon, color: $0.color, isEnabled: true) }
        }
        if taskCategorySettings.isEmpty {
            taskCategorySettings = TaskCategory.allCases.map { EditableTaskCategory(name: $0.displayName, icon: $0.icon, color: $0.color, isEnabled: true) }
        }
        if transactionCategorySettings.isEmpty {
            transactionCategorySettings = TransactionCategory.allCases.map {
                EditableTransactionCategory(name: $0.displayName, icon: $0.icon, color: defaultColor(for: $0), isEnabled: true)
            }
        }
    }
    
    private func saveEditableSettings() {
        if let encoded = try? JSONEncoder().encode(accountTypeSettings) {
            userDefaults.set(encoded, forKey: accountTypeSettingsKey)
        }
        if let encoded = try? JSONEncoder().encode(taskCategorySettings) {
            userDefaults.set(encoded, forKey: taskCategorySettingsKey)
        }
        if let encoded = try? JSONEncoder().encode(transactionCategorySettings) {
            userDefaults.set(encoded, forKey: transactionCategorySettingsKey)
        }
    }

    // MARK: - 设置映射与启用过滤
    struct AccountTypeMeta { let name: String; let icon: String; let color: String; let isEnabled: Bool }
    struct TaskCategoryMeta { let name: String; let icon: String; let color: String; let isEnabled: Bool }
    struct TransactionCategoryMeta { let name: String; let icon: String; let color: String; let isEnabled: Bool }

    private func alignedSetting<T>(index: Int, in array: [T]) -> T? { index < array.count ? array[index] : nil }

    func accountTypeMeta(for type: AccountType) -> AccountTypeMeta {
        let all = AccountType.allCases
        let idx = all.firstIndex(of: type) ?? 0
        let setting = alignedSetting(index: idx, in: accountTypeSettings)
        return AccountTypeMeta(
            name: setting?.name ?? type.displayName,
            icon: setting?.icon ?? type.icon,
            color: setting?.color ?? type.color,
            isEnabled: setting?.isEnabled ?? true
        )
    }

    func taskCategoryMeta(for category: TaskCategory) -> TaskCategoryMeta {
        let all = TaskCategory.allCases
        let idx = all.firstIndex(of: category) ?? 0
        let setting = alignedSetting(index: idx, in: taskCategorySettings)
        return TaskCategoryMeta(
            name: setting?.name ?? category.displayName,
            icon: setting?.icon ?? category.icon,
            color: setting?.color ?? category.color,
            isEnabled: setting?.isEnabled ?? true
        )
    }

    func transactionCategoryMeta(for category: TransactionCategory) -> TransactionCategoryMeta {
        let all = TransactionCategory.allCases
        let idx = all.firstIndex(of: category) ?? 0
        let setting = alignedSetting(index: idx, in: transactionCategorySettings)
        return TransactionCategoryMeta(
            name: setting?.name ?? category.displayName,
            icon: setting?.icon ?? category.icon,
            color: setting?.color ?? defaultColor(for: category),
            isEnabled: setting?.isEnabled ?? true
        )
    }

    var enabledAccountTypes: [AccountType] {
        AccountType.allCases.enumerated().compactMap { (idx, t) in
            let enabled = alignedSetting(index: idx, in: accountTypeSettings)?.isEnabled ?? true
            return enabled ? t : nil
        }
    }

    var enabledTaskCategories: [TaskCategory] {
        TaskCategory.allCases.enumerated().compactMap { (idx, c) in
            let enabled = alignedSetting(index: idx, in: taskCategorySettings)?.isEnabled ?? true
            return enabled ? c : nil
        }
    }

    func enabledTransactionCategories(for type: TransactionType) -> [TransactionCategory] {
        let base: [TransactionCategory]
        switch type {
        case .income: base = [.salary, .bonus, .allowance, .gift, .reward]
        case .expense: base = [.food, .clothing, .entertainment, .education, .transportation, .shopping, .penalty]
        case .transfer: base = [.transfer, .investment, .saving]
        }
        return base.filter { transactionCategoryMeta(for: $0).isEnabled }
    }

    private func defaultColor(for category: TransactionCategory) -> String {
        switch category {
        case .salary, .bonus, .allowance, .gift, .reward:
            return "green"
        case .food, .clothing, .entertainment, .education, .transportation, .shopping, .penalty:
            return "red"
        case .transfer, .investment, .saving:
            return "blue"
        }
    }

    // MARK: - 可编辑设置 CRUD
    func addAccountType(name: String, icon: String, color: String) {
        accountTypeSettings.append(EditableAccountType(name: name, icon: icon, color: color, isEnabled: true))
        saveEditableSettings()
    }
    func updateAccountType(_ item: EditableAccountType) {
        if let idx = accountTypeSettings.firstIndex(where: { $0.id == item.id }) { accountTypeSettings[idx] = item; saveEditableSettings() }
    }
    func deleteAccountTypes(at offsets: IndexSet) { accountTypeSettings.remove(atOffsets: offsets); saveEditableSettings() }

    func addTaskCategory(name: String, icon: String, color: String) {
        taskCategorySettings.append(EditableTaskCategory(name: name, icon: icon, color: color, isEnabled: true))
        saveEditableSettings()
    }
    func updateTaskCategory(_ item: EditableTaskCategory) {
        if let idx = taskCategorySettings.firstIndex(where: { $0.id == item.id }) { taskCategorySettings[idx] = item; saveEditableSettings() }
    }
    func deleteTaskCategories(at offsets: IndexSet) { taskCategorySettings.remove(atOffsets: offsets); saveEditableSettings() }

    func addTransactionCategory(name: String, icon: String, color: String) {
        transactionCategorySettings.append(EditableTransactionCategory(name: name, icon: icon, color: color, isEnabled: true))
        saveEditableSettings()
    }
    func updateTransactionCategory(_ item: EditableTransactionCategory) {
        if let idx = transactionCategorySettings.firstIndex(where: { $0.id == item.id }) { transactionCategorySettings[idx] = item; saveEditableSettings() }
    }
    func deleteTransactionCategories(at offsets: IndexSet) { transactionCategorySettings.remove(atOffsets: offsets); saveEditableSettings() }

    // MARK: - 云同步
    private func buildSnapshot() -> FamilyBankSnapshot {
        FamilyBankSnapshot(members: familyMembers, templates: taskTemplates, updatedAt: Date())
    }
    
    private func saveToCloud() {
        let snapshot = buildSnapshot()
        cloud.saveSnapshot(snapshot) { _ in
            self.userDefaults.set(Date().timeIntervalSince1970, forKey: "LastLocalUpdate")
        }
    }
    
    private func syncFromCloudIfNewer() {
        cloud.fetchSnapshot { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure:
                break
            case .success(let snap):
                guard let snap = snap else { return }
                // 本地更新时间
                let localUpdatedAt = Date(timeIntervalSince1970: self.userDefaults.double(forKey: "LastLocalUpdate"))
                if snap.updatedAt > localUpdatedAt {
                    DispatchQueue.main.async {
                        self.familyMembers = snap.members
                        self.taskTemplates = snap.templates
                        if self.currentMember == nil { self.currentMember = self.familyMembers.first }
                        self.userDefaults.set(Date().timeIntervalSince1970, forKey: "LastLocalUpdate")
                    }
                }
            }
        }
    }
    
    // MARK: - 默认家庭设置
    func setupDefaultFamily() {
        // 创建默认家庭成员
        let parent = FamilyMember(name: "爸爸", age: 35, role: .parent)
        let child1 = FamilyMember(name: "小明", age: 12, role: .child)
        let child2 = FamilyMember(name: "小红", age: 9, role: .child)
        
        // 为每个成员设置默认账户
        var parentWithAccounts = parent
        parentWithAccounts.accounts = [
            Account(name: "工资账户", type: .salary, initialBalance: 5000),
            Account(name: "奖金账户", type: .bonus, initialBalance: 1000),
            Account(name: "消费账户", type: .spending, initialBalance: 2000)
        ]
        
        var child1WithAccounts = child1
        child1WithAccounts.accounts = [
            Account(name: "零花钱", type: .salary, initialBalance: 100),
            Account(name: "梦想基金", type: .dreamFund, initialBalance: 50, goal: 500),
            Account(name: "长期基金", type: .longTermFund, initialBalance: 200, goal: 1000)
        ]
        
        var child2WithAccounts = child2
        child2WithAccounts.accounts = [
            Account(name: "零花钱", type: .salary, initialBalance: 80),
            Account(name: "梦想基金", type: .dreamFund, initialBalance: 30, goal: 300),
            Account(name: "长期基金", type: .longTermFund, initialBalance: 150, goal: 800)
        ]
        
        familyMembers = [parentWithAccounts, child1WithAccounts, child2WithAccounts]
        currentMember = parentWithAccounts
        saveData()
    }

    // MARK: - 恢复出厂设置（清空数据）
    func resetAllDataToEmpty() {
        userDefaults.removeObject(forKey: familyMembersKey)
        userDefaults.removeObject(forKey: taskTemplatesKey)
        familyMembers = []
        taskTemplates = []
        currentMember = nil
        saveData()
    }

    // MARK: - 载入示例数据（可选）
    func loadSampleData() {
        setupDefaultFamily()
        setupDefaultTaskTemplates()
    }

    // MARK: - 手动控制（供设置页调用）
    func performManualCloudUpload(_ done: @escaping (Bool) -> Void) {
        let snapshot = FamilyBankSnapshot(members: familyMembers, templates: taskTemplates, updatedAt: Date())
        cloud.saveSnapshot(snapshot) { result in
            switch result {
            case .success:
                self.userDefaults.set(Date().timeIntervalSince1970, forKey: "LastLocalUpdate")
                done(true)
            case .failure:
                done(false)
            }
        }
    }
    
    func performManualCloudDownload(_ done: @escaping (Bool) -> Void) {
        cloud.fetchSnapshot { result in
            switch result {
            case .failure:
                done(false)
            case .success(let snap):
                guard let snap = snap else { done(true); return }
                DispatchQueue.main.async {
                    self.familyMembers = snap.members
                    self.taskTemplates = snap.templates
                    if self.currentMember == nil { self.currentMember = self.familyMembers.first }
                    self.userDefaults.set(Date().timeIntervalSince1970, forKey: "LastLocalUpdate")
                    done(true)
                }
            }
        }
    }
    
    // MARK: - 成员管理
    func addMember(_ member: FamilyMember) {
        familyMembers.append(member)
        saveData()
    }
    
    func updateMember(_ member: FamilyMember) {
        if let index = familyMembers.firstIndex(where: { $0.id == member.id }) {
            familyMembers[index] = member
            if currentMember?.id == member.id {
                currentMember = member
            }
            saveData()
        }
    }
    
    func deleteMember(_ member: FamilyMember) {
        familyMembers.removeAll { $0.id == member.id }
        if currentMember?.id == member.id {
            currentMember = familyMembers.first
        }
        saveData()
    }
    
    // MARK: - 账户管理
    func addAccount(to member: FamilyMember, account: Account) {
        if let index = familyMembers.firstIndex(where: { $0.id == member.id }) {
            familyMembers[index].accounts.append(account)
            updateMember(familyMembers[index])
        }
    }
    
    func updateAccount(for member: FamilyMember, account: Account) {
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }),
           let accountIndex = familyMembers[memberIndex].accounts.firstIndex(where: { $0.id == account.id }) {
            familyMembers[memberIndex].accounts[accountIndex] = account
            updateMember(familyMembers[memberIndex])
        }
    }
    
    func deleteAccount(from member: FamilyMember, account: Account) {
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }) {
            familyMembers[memberIndex].accounts.removeAll { $0.id == account.id }
            updateMember(familyMembers[memberIndex])
        }
    }
    
    // 删除账户及其交易记录
    func deleteAccountAndTransactions(from member: FamilyMember, account: Account) {
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }) {
            // 直接移除该账户（交易记录一并随账户移除）
            familyMembers[memberIndex].accounts.removeAll { $0.id == account.id }
            updateMember(familyMembers[memberIndex])
        }
    }
    
    // MARK: - 交易管理
    func addTransaction(to account: Account, transaction: Transaction, for member: FamilyMember) {
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }),
           let accountIndex = familyMembers[memberIndex].accounts.firstIndex(where: { $0.id == account.id }) {
            
            var updatedAccount = account
            updatedAccount.transactions.append(transaction)
            
            // 更新账户余额
            switch transaction.type {
            case .income:
                updatedAccount.balance += transaction.amount
            case .expense:
                updatedAccount.balance -= transaction.amount
            case .transfer:
                // 转账逻辑在transferFunds中处理
                break
            }
            
            familyMembers[memberIndex].accounts[accountIndex] = updatedAccount
            updateMember(familyMembers[memberIndex])
        }
    }
    
    func transferFunds(from fromAccount: Account, to toAccount: Account, amount: Double, description: String, member: FamilyMember) {
        guard fromAccount.balance >= amount else { return }
        
        let transferTransaction = Transaction(
            amount: amount,
            type: .transfer,
            category: .transfer,
            description: description,
            memberId: member.id,
            fromAccount: fromAccount.name,
            toAccount: toAccount.name
        )
        
        // 从源账户扣除
        var updatedFromAccount = fromAccount
        updatedFromAccount.balance -= amount
        updatedFromAccount.transactions.append(transferTransaction)
        
        // 向目标账户添加
        var updatedToAccount = toAccount
        updatedToAccount.balance += amount
        updatedToAccount.transactions.append(transferTransaction)
        
        // 更新账户
        updateAccount(for: member, account: updatedFromAccount)
        updateAccount(for: member, account: updatedToAccount)
    }
    
    // MARK: - 任务管理
    func addTask(_ task: Task, to member: FamilyMember) {
        if let index = familyMembers.firstIndex(where: { $0.id == member.id }) {
            familyMembers[index].tasks.append(task)
            updateMember(familyMembers[index])
        }
    }
    
    func updateTask(_ task: Task, for member: FamilyMember) {
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }),
           let taskIndex = familyMembers[memberIndex].tasks.firstIndex(where: { $0.id == task.id }) {
            familyMembers[memberIndex].tasks[taskIndex] = task
            updateMember(familyMembers[memberIndex])
        }
    }
    
    func completeTask(_ task: Task, for member: FamilyMember) {
        // 检查任务是否已经完成，如果已完成则直接返回，防止重复奖励
        if task.status == .completed {
            return
        }
        
        var updatedTask = task
        updatedTask.status = .completed
        updatedTask.completedDate = Date()
        
        // 处理奖励（优先消费账户，其次工资账户，其次任意账户；若无账户则为成员创建一个“零花钱”工资账户）
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }) {
            var targetAccount: Account?
            let accounts = familyMembers[memberIndex].accounts
            targetAccount = accounts.first(where: { $0.type == .spending })
                ?? accounts.first(where: { $0.type == .salary })
                ?? accounts.first

            // 若该成员没有任何账户，则创建一个默认“零花钱（工资账户）”
            if targetAccount == nil {
                var updatedMember = familyMembers[memberIndex]
                let defaultAccount = Account(name: "零花钱", type: .salary, initialBalance: 0)
                updatedMember.accounts.append(defaultAccount)
                familyMembers[memberIndex] = updatedMember
                updateMember(updatedMember)
                targetAccount = defaultAccount
            }

            if let targetAccount = targetAccount {
                let rewardTransaction = Transaction(
                    amount: task.reward,
                    type: .income,
                    category: .reward,
                    description: "完成任务奖励：\(task.title)",
                    memberId: member.id
                )
                addTransaction(to: targetAccount, transaction: rewardTransaction, for: member)
            }
        }
        
        updateTask(updatedTask, for: member)
    }
    
    // MARK: - 统计功能
    func getTotalBalance(for member: FamilyMember) -> Double {
        return member.accounts.reduce(0) { $0 + $1.balance }
    }
    
    func getMonthlyIncome(for member: FamilyMember) -> Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        
        let allTransactions = member.accounts.flatMap { $0.transactions }
        let monthlyTransactions = allTransactions.filter { $0.type == .income && $0.date >= startOfMonth }
        return monthlyTransactions.reduce(0) { $0 + $1.amount }
    }
    
    func getMonthlyExpense(for member: FamilyMember) -> Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        
        let allTransactions = member.accounts.flatMap { $0.transactions }
        let monthlyTransactions = allTransactions.filter { $0.type == .expense && $0.date >= startOfMonth }
        return monthlyTransactions.reduce(0) { $0 + $1.amount }
    }
    
    func getPendingTasks(for member: FamilyMember) -> [Task] {
        return member.tasks.filter { $0.status == .pending || $0.status == .inProgress }
    }
    
    func getCompletedTasks(for member: FamilyMember) -> [Task] {
        return member.tasks.filter { $0.status == .completed }
    }
    
    // MARK: - 任务模版管理
    func setupDefaultTaskTemplates() {
        let defaultTemplates = [
            // 学习类任务
            TaskTemplate(title: "完成作业", description: "按时完成当天所有作业", type: .daily, reward: 5.0, category: .study),
            TaskTemplate(title: "阅读30分钟", description: "阅读课外书籍30分钟", type: .daily, reward: 3.0, category: .study),
            TaskTemplate(title: "复习功课", description: "复习当天学习的课程内容", type: .daily, reward: 4.0, category: .study),
            TaskTemplate(title: "完成周测", description: "完成本周的测试并取得好成绩", type: .weekly, reward: 15.0, category: .study),
            
            // 家务类任务
            TaskTemplate(title: "整理房间", description: "保持房间整洁有序", type: .daily, reward: 2.0, category: .housework),
            TaskTemplate(title: "洗碗", description: "帮助洗碗和整理厨房", type: .daily, reward: 3.0, category: .housework),
            TaskTemplate(title: "倒垃圾", description: "及时倒掉家里的垃圾", type: .daily, reward: 1.0, category: .housework),
            TaskTemplate(title: "大扫除", description: "参与家庭大扫除活动", type: .weekly, reward: 10.0, category: .housework),
            
            // 运动类任务
            TaskTemplate(title: "运动30分钟", description: "进行体育锻炼30分钟", type: .daily, reward: 4.0, category: .exercise),
            TaskTemplate(title: "户外活动", description: "参加户外活动或运动", type: .weekly, reward: 8.0, category: .exercise),
            
            // 行为类任务
            TaskTemplate(title: "按时起床", description: "在规定时间前起床", type: .daily, reward: 2.0, category: .behavior),
            TaskTemplate(title: "按时睡觉", description: "在规定时间前睡觉", type: .daily, reward: 2.0, category: .behavior),
            TaskTemplate(title: "礼貌待人", description: "对家人和朋友保持礼貌", type: .daily, reward: 1.0, category: .behavior),
            
            // 理财类任务
            TaskTemplate(title: "记账", description: "记录当天的收支情况", type: .daily, reward: 2.0, category: .finance),
            TaskTemplate(title: "存钱", description: "将零花钱存入储蓄账户", type: .weekly, reward: 5.0, category: .finance),
            TaskTemplate(title: "制定预算", description: "制定下周的消费预算", type: .weekly, reward: 8.0, category: .finance),
            
            // 社交类任务
            TaskTemplate(title: "帮助他人", description: "主动帮助家人或朋友", type: .daily, reward: 3.0, category: .social),
            TaskTemplate(title: "参加聚会", description: "积极参加家庭或朋友聚会", type: .monthly, reward: 15.0, category: .social),
            
            // 创意类任务
            TaskTemplate(title: "画画", description: "创作一幅画作", type: .weekly, reward: 6.0, category: .creative),
            TaskTemplate(title: "手工制作", description: "完成一个手工作品", type: .weekly, reward: 8.0, category: .creative),
            TaskTemplate(title: "写日记", description: "记录今天的感受和想法", type: .daily, reward: 2.0, category: .creative)
        ]
        
        taskTemplates = defaultTemplates
        saveData()
    }
    
    func addTaskTemplate(_ template: TaskTemplate) {
        taskTemplates.append(template)
        saveData()
    }
    
    func updateTaskTemplate(_ template: TaskTemplate) {
        if let index = taskTemplates.firstIndex(where: { $0.id == template.id }) {
            taskTemplates[index] = template
            saveData()
        }
    }
    
    func deleteTaskTemplate(_ template: TaskTemplate) {
        taskTemplates.removeAll { $0.id == template.id }
        saveData()
    }
    
    func publishTaskFromTemplate(_ template: TaskTemplate, to member: FamilyMember, dueDate: Date? = nil) {
        let task = Task(
            title: template.title,
            description: template.description,
            type: template.type,
            assignedTo: member.id,
            reward: template.reward,
            penalty: template.penalty,
            dueDate: dueDate
        )
        addTask(task, to: member)
    }
    
    func publishMultipleTasksFromTemplates(_ templates: [TaskTemplate], to member: FamilyMember) {
        for template in templates {
            publishTaskFromTemplate(template, to: member)
        }
    }
    
    func getActiveTaskTemplates() -> [TaskTemplate] {
        return taskTemplates.filter { $0.isActive }
    }
    
    func getTaskTemplatesByCategory(_ category: TaskCategory) -> [TaskTemplate] {
        return taskTemplates.filter { $0.category == category && $0.isActive }
    }

    // MARK: - 任务广场（基于模板的发布/完成）
    func publishTemplate(_ template: TaskTemplate, isRecurring: Bool) {
        if let idx = taskTemplates.firstIndex(where: { $0.id == template.id }) {
            taskTemplates[idx].isPublished = true
            taskTemplates[idx].isRecurring = isRecurring
            saveData()
        }
    }
    
    func unpublishTemplate(_ template: TaskTemplate) {
        if let idx = taskTemplates.firstIndex(where: { $0.id == template.id }) {
            taskTemplates[idx].isPublished = false
            saveData()
        }
    }
    
    func getTaskPlazaTemplates() -> [TaskTemplate] {
        taskTemplates.filter { $0.isActive && $0.isPublished }
    }
    
    // 在任务广场完成一个模板任务，需指定完成人员
    func completeTemplateTask(_ template: TaskTemplate, by member: FamilyMember) {
        // 从模板生成一次任务记录到该成员
        let task = Task(
            title: template.title,
            description: template.description,
            type: template.type,
            assignedTo: member.id,
            reward: template.reward,
            penalty: template.penalty,
            dueDate: nil
        )
        addTask(task, to: member)
        completeTask(task, for: member)
        // 如果是一次性任务，完成后下架
        if !template.isRecurring {
            unpublishTemplate(template)
        }
    }
} 