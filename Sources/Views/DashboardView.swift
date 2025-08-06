import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 成员选择器
                    memberSelector
                    
                    if let member = selectedMember ?? familyBankManager.currentMember {
                        // 总资产概览
                        totalBalanceCard(for: member)
                        
                        // 月度收支统计
                        monthlyStatsCard(for: member)
                        
                        // 账户列表
                        accountsOverview(for: member)
                        
                        // 待完成任务
                        pendingTasksCard(for: member)
                        
                        // 最近交易
                        recentTransactionsCard(for: member)
                    }
                }
                .padding()
            }
            .navigationTitle("家庭银行")
            .navigationBarTitleDisplayMode(.large)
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
    
    private func totalBalanceCard(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
                Text("总资产")
                    .font(.headline)
                Spacer()
            }
            
            Text("¥\(familyBankManager.getTotalBalance(for: member), specifier: "%.2f")")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func monthlyStatsCard(for member: FamilyMember) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundColor(.green)
                    Text("本月收入")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Text("¥\(familyBankManager.getMonthlyIncome(for: member), specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 8) {
                HStack {
                    Text("本月支出")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Image(systemName: "arrow.down.circle.fill")
                        .foregroundColor(.red)
                }
                Text("¥\(familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func accountsOverview(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(.blue)
                Text("我的账户")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: AccountsView()) {
                    Text("查看全部")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(member.accounts.prefix(4)) { account in
                    AccountCard(account: account)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func pendingTasksCard(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checklist")
                    .foregroundColor(.orange)
                Text("待完成任务")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: TasksView()) {
                    Text("查看全部")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            let pendingTasks = familyBankManager.getPendingTasks(for: member)
            if pendingTasks.isEmpty {
                Text("暂无待完成任务")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ForEach(pendingTasks.prefix(3)) { task in
                    TaskRow(task: task, member: member)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func recentTransactionsCard(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "list.bullet")
                    .foregroundColor(.purple)
                Text("最近交易")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: TransactionsView()) {
                    Text("查看全部")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            let allTransactions = member.accounts.flatMap { $0.transactions }
                .sorted { $0.date > $1.date }
                .prefix(5)
            
            if allTransactions.isEmpty {
                Text("暂无交易记录")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ForEach(Array(allTransactions), id: \.id) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct MemberCard: View {
    let member: FamilyMember
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: member.avatar)
                .font(.title)
                .foregroundColor(isSelected ? .white : .blue)
            
            Text(member.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
            
            Text(member.role.displayName)
                .font(.caption)
                .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
        }
        .padding()
        .background(isSelected ? Color.blue : Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct AccountCard: View {
    let account: Account
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: account.type.icon)
                    .foregroundColor(Color(account.type.color))
                Text(account.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
            }
            
            Text("¥\(account.balance, specifier: "%.2f")")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            if let goal = account.goal {
                ProgressView(value: account.balance, total: goal)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(account.type.color)))
                
                Text("目标: ¥\(goal, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(radius: 2)
    }
}

struct TaskRow: View {
    let task: Task
    let member: FamilyMember
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var isCompleting = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(task.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("+¥\(task.reward, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.green)
                
                // 只在任务未完成时显示"完成"按钮
                if task.status != .completed {
                    Button("完成") {
                        isCompleting = true
                        familyBankManager.completeTask(task, for: member)
                        
                        // 短暂延迟后重置状态，防止快速重复点击
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            isCompleting = false
                        }
                    }
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(isCompleting ? Color.gray : Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(4)
                    .disabled(isCompleting)
                } else {
                    // 任务已完成时显示状态
                    Text("已完成")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            Image(systemName: transaction.type.icon)
                .foregroundColor(transaction.type == .income ? .green : .red)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(.subheadline)
                    .lineLimit(1)
                
                Text(transaction.category.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(transaction.type == .income ? "+" : "-")¥\(transaction.amount, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                
                Text(transaction.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DashboardView()
        .environmentObject(FamilyBankManager())
} 