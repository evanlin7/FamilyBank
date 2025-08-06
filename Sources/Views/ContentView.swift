import SwiftUI

struct ContentView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    var body: some View {
        if horizontalSizeClass == .regular {
            // iPad横屏模式 - 使用分屏布局
            iPadLayout()
        } else {
            // iPhone/竖屏模式 - 使用TabView
            PhoneLayout()
        }
    }
}

// iPad专用布局
struct iPadLayout: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedTab: Int = 0
    
    var body: some View {
        NavigationView {
            // 侧边栏
            SidebarView(selectedTab: $selectedTab)
                .frame(minWidth: 300, maxWidth: 350)
            
            // 主内容区域
            MainContentView(selectedTab: selectedTab)
        }
        .navigationViewStyle(DoubleColumnNavigationViewStyle())
    }
}

// 侧边栏视图
struct SidebarView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题
            VStack(alignment: .leading, spacing: 16) {
                Text("家庭银行")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // 成员选择器
                memberSelector
                
                if let member = selectedMember ?? familyBankManager.currentMember {
                    // 总资产概览
                    totalBalanceCard(for: member)
                    
                    // 月度收支统计
                    monthlyStatsCard(for: member)
                }
            }
            .padding()
            
            Divider()
            
            // 导航菜单
            VStack(spacing: 0) {
                ForEach(0..<5) { index in
                    NavigationItem(
                        title: getTabTitle(index),
                        icon: getTabIcon(index),
                        isSelected: selectedTab == index
                    ) {
                        selectedTab = index
                    }
                }
            }
            
            Spacer()
        }
        .background(Color(.systemGray6))
    }
    
    private var memberSelector: some View {
        VStack(spacing: 12) {
            ForEach(familyBankManager.familyMembers) { member in
                MemberCard(member: member, isSelected: selectedMember?.id == member.id || (selectedMember == nil && familyBankManager.currentMember?.id == member.id))
                    .onTapGesture {
                        selectedMember = member
                    }
            }
        }
    }
    
    private func totalBalanceCard(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(.green)
                Text("总资产")
                    .font(.headline)
            }
            
            Text("¥\(familyBankManager.getTotalBalance(for: member), specifier: "%.2f")")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private func monthlyStatsCard(for member: FamilyMember) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(.green)
                Text("本月收入: ¥\(familyBankManager.getMonthlyIncome(for: member), specifier: "%.2f")")
                    .font(.subheadline)
                Spacer()
            }
            
            HStack {
                Image(systemName: "arrow.down.circle.fill")
                    .foregroundColor(.red)
                Text("本月支出: ¥\(familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                    .font(.subheadline)
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private func getTabTitle(_ index: Int) -> String {
        switch index {
        case 0: return "首页"
        case 1: return "账户"
        case 2: return "任务"
        case 3: return "交易"
        case 4: return "设置"
        default: return ""
        }
    }
    
    private func getTabIcon(_ index: Int) -> String {
        switch index {
        case 0: return "house.fill"
        case 1: return "creditcard.fill"
        case 2: return "checklist"
        case 3: return "list.bullet"
        case 4: return "gear"
        default: return ""
        }
    }
}

// 导航项组件
struct NavigationItem: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(isSelected ? .white : .primary)
                    .frame(width: 24)
                
                Text(title)
                    .foregroundColor(isSelected ? .white : .primary)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 主内容区域
struct MainContentView: View {
    let selectedTab: Int
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    var body: some View {
        Group {
            switch selectedTab {
            case 0:
                iPadDashboardView()
            case 1:
                AccountsView()
            case 2:
                TasksView()
            case 3:
                TransactionsView()
            case 4:
                SettingsView()
            default:
                iPadDashboardView()
            }
        }
        .navigationTitle(getTabTitle(selectedTab))
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func getTabTitle(_ index: Int) -> String {
        switch index {
        case 0: return "首页"
        case 1: return "账户管理"
        case 2: return "任务管理"
        case 3: return "交易记录"
        case 4: return "设置"
        default: return ""
        }
    }
}

// iPad专用首页视图
struct iPadDashboardView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                // 账户概览
                accountsOverview(for: selectedMember ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first!)
                
                // 待完成任务
                pendingTasksCard(for: selectedMember ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first!)
                
                // 最近交易
                recentTransactionsCard(for: selectedMember ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first!)
            }
            .padding()
        }
    }
    
    private func accountsOverview(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(.blue)
                Text("我的账户")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                NavigationLink(destination: AccountsView()) {
                    Text("查看全部")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(member.accounts) { account in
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
                    .font(.title2)
                    .fontWeight(.semibold)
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
                ForEach(pendingTasks.prefix(5)) { task in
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
                    .font(.title2)
                    .fontWeight(.semibold)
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

// iPhone/竖屏模式布局
struct PhoneLayout: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    var body: some View {
        TabView(selection: $familyBankManager.selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("首页")
                }
                .tag(0)
            
            AccountsView()
                .tabItem {
                    Image(systemName: "creditcard.fill")
                    Text("账户")
                }
                .tag(1)
            
            TasksView()
                .tabItem {
                    Image(systemName: "checklist")
                    Text("任务")
                }
                .tag(2)
            
            TransactionsView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("交易")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("设置")
                }
                .tag(4)
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .environmentObject(FamilyBankManager())
} 