import Foundation
import SwiftUI

class FamilyBankManager: ObservableObject {
    @Published var familyMembers: [FamilyMember] = []
    @Published var currentMember: FamilyMember?
    @Published var selectedTab: Int = 0
    @Published var taskTemplates: [TaskTemplate] = []
    
    private let userDefaults = UserDefaults.standard
    private let familyMembersKey = "FamilyMembers"
    private let taskTemplatesKey = "TaskTemplates"
    
    init() {
        loadData()
        if familyMembers.isEmpty {
            setupDefaultFamily()
        }
        if taskTemplates.isEmpty {
            setupDefaultTaskTemplates()
        }
        // 确保currentMember不为nil
        if currentMember == nil && !familyMembers.isEmpty {
            currentMember = familyMembers.first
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
        
        // 处理奖励
        if let memberIndex = familyMembers.firstIndex(where: { $0.id == member.id }),
           let spendingAccount = familyMembers[memberIndex].accounts.first(where: { $0.type == .spending || $0.type == .salary }) {
            
            let rewardTransaction = Transaction(
                amount: task.reward,
                type: .income,
                category: .reward,
                description: "完成任务奖励：\(task.title)",
                memberId: member.id
            )
            
            addTransaction(to: spendingAccount, transaction: rewardTransaction, for: member)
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
} 