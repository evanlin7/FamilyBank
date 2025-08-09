import SwiftUI

struct AccountsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddAccount = false
    @State private var showingTransfer = false
    @State private var selectedAccount: Account?
    @State private var showAllMembersView = false
    @State private var showingDeleteAlert = false
    @State private var accountPendingDeletion: Account?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 成员选择器
                memberSelector
                
                if let member = selectedMember ?? familyBankManager.currentMember {
                    // 总资产概览
                    totalBalanceSection(for: member)
                    
                    // 账户列表
                    accountsList
                    
                    // 操作按钮
                    actionButtons
                }
            }
            .padding()
        }
        .navigationTitle("账户管理")
        .navigationBarTitleDisplayMode(.large)
        .alert("确认删除账户？", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                if let account = accountPendingDeletion, let member = selectedMember ?? familyBankManager.currentMember {
                    familyBankManager.deleteAccountAndTransactions(from: member, account: account)
                    if selectedAccount?.id == account.id { selectedAccount = nil }
                    accountPendingDeletion = nil
                }
            }
        } message: {
            Text("删除后将移除该账户及其所有交易记录，且不可恢复。")
        }
        .sheet(isPresented: $showingAddAccount) {
            AddAccountView { account in
                if let member = selectedMember ?? familyBankManager.currentMember {
                    familyBankManager.addAccount(to: member, account: account)
                }
            }
        }
        .sheet(isPresented: $showingTransfer) {
            TransferView(fromAccount: nil, member: selectedMember ?? familyBankManager.currentMember)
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
    
    private func totalBalanceSection(for member: FamilyMember) -> some View {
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
    
    private var accountsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("我的账户")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                ForEach(selectedMember?.accounts ?? familyBankManager.currentMember?.accounts ?? []) { account in
                    AccountCard(account: account)
                        .onTapGesture { selectedAccount = account }
                        .contextMenu {
                            Button(role: .destructive) {
                                accountPendingDeletion = account
                                showingDeleteAlert = true
                            } label: {
                                Label("删除账户", systemImage: "trash")
                            }
                        }
                }
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button(action: { showingAddAccount = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("添加账户")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            
            Button(action: { showingTransfer = true }) {
                HStack {
                    Image(systemName: "arrow.left.arrow.right.circle.fill")
                    Text("转账")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
    }
}

// iPad专用账户视图
struct iPadAccountsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddAccount = false
    @State private var showingTransfer = false
    @State private var selectedAccount: Account?
    @State private var showAllMembersView = false
    
    var body: some View {
        NavigationView {
            if showAllMembersView {
                // 平铺展示所有成员账户信息
                AllMembersAccountsView()
                    .navigationTitle("所有成员账户")
                    .navigationBarTitleDisplayMode(.large)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { showAllMembersView.toggle() }) {
                                Image(systemName: "person.2")
                            }
                        }
                    }
            } else {
                // 原有的单成员视图
                HStack(spacing: 0) {
                    // 左侧面板
                    VStack(spacing: 0) {
                        // 成员选择器
                        memberSelector
                            .padding()
                        
                        Divider()
                        
                        // 总资产显示
                        if let member = selectedMember ?? familyBankManager.currentMember {
                            totalBalanceSection(for: member)
                                .padding()
                            
                            Divider()
                        }
                        
                        // 账户列表
                        accountsList
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    .frame(width: 400)
                    .background(Color(.systemGray6))
                    
                    Divider()
                    
                    // 右侧详情面板
                    if let account = selectedAccount {
                        if let member = selectedMember ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first {
                            AccountDetailView(account: account, member: member)
                        } else {
                            VStack {
                                Text("请先添加成员")
                                    .foregroundColor(.secondary)
                            }
                        }
                    } else {
                        // 空状态
                        VStack {
                            Image(systemName: "creditcard")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("选择一个账户查看详情")
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .navigationTitle("账户管理")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: { showAllMembersView.toggle() }) {
                            Image(systemName: "square.grid.2x2")
                        }
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingAddAccount = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAddAccount) {
                    AddAccountView { account in
                        if let member = selectedMember ?? familyBankManager.currentMember {
                            familyBankManager.addAccount(to: member, account: account)
                        }
                    }
                }
                .sheet(isPresented: $showingTransfer) {
                    if let account = selectedAccount,
                       let member = selectedMember ?? familyBankManager.currentMember {
                        TransferView(fromAccount: account, member: member)
                    }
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
                            selectedAccount = nil
                        }
                }
            }
        }
    }
    
    private func totalBalanceSection(for member: FamilyMember) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("总资产")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(familyBankManager.getTotalBalance(for: member), specifier: "%.2f")")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("本月收入")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(familyBankManager.getMonthlyIncome(for: member), specifier: "%.2f")")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("本月支出")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    let netIncome = familyBankManager.getMonthlyIncome(for: member) - familyBankManager.getMonthlyExpense(for: member)
                    Text("净收入")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(netIncome, specifier: "%.2f")")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(netIncome >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private var accountsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("账户列表")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let member = selectedMember ?? familyBankManager.currentMember {
                if member.accounts.isEmpty {
                    Text("暂无账户")
                        .foregroundColor(.secondary)
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(member.accounts) { account in
                                AccountListItem(account: account, isSelected: selectedAccount?.id == account.id)
                                    .onTapGesture {
                                        selectedAccount = account
                                    }
                            }
                        }
                    }
                }
            }
        }
    }
}

// 平铺展示所有成员账户信息的视图
struct AllMembersAccountsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedAccount: Account?
    @State private var selectedMember: FamilyMember?
    @State private var showingTransfer = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 总体概览
                overallSummarySection
                
                // 每个成员的账户信息
                ForEach(familyBankManager.familyMembers) { member in
                    memberAccountsSection(for: member)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showingTransfer) {
            if let account = selectedAccount,
               let member = selectedMember {
                TransferView(fromAccount: account, member: member)
            }
        }
    }
    
    // 总体概览部分
    private var overallSummarySection: some View {
        VStack(spacing: 16) {
            Text("家庭总览")
                .font(.title2)
                .fontWeight(.bold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                SummaryCard(
                    title: "总资产",
                    value: String(format: "¥%.2f", familyBankManager.familyMembers.reduce(0) { $0 + familyBankManager.getTotalBalance(for: $1) }),
                    color: .green,
                    icon: "creditcard.fill"
                )
                
                SummaryCard(
                    title: "本月总收入",
                    value: String(format: "¥%.2f", familyBankManager.familyMembers.reduce(0) { $0 + familyBankManager.getMonthlyIncome(for: $1) }),
                    color: .green,
                    icon: "arrow.up.circle.fill"
                )
                
                SummaryCard(
                    title: "本月总支出",
                    value: String(format: "¥%.2f", familyBankManager.familyMembers.reduce(0) { $0 + familyBankManager.getMonthlyExpense(for: $1) }),
                    color: .red,
                    icon: "arrow.down.circle.fill"
                )
                
                SummaryCard(
                    title: "净收入",
                    value: String(format: "¥%.2f", familyBankManager.familyMembers.reduce(0) { $0 + (familyBankManager.getMonthlyIncome(for: $1) - familyBankManager.getMonthlyExpense(for: $1)) }),
                    color: .blue,
                    icon: "chart.line.uptrend.xyaxis"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    // 单个成员的账户信息部分
    private func memberAccountsSection(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // 成员标题和统计
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(member.role.displayName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("总资产: ¥\(familyBankManager.getTotalBalance(for: member), specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    Text("本月净收入: ¥\(familyBankManager.getMonthlyIncome(for: member) - familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // 账户网格
            if member.accounts.isEmpty {
                Text("暂无账户")
                    .foregroundColor(.secondary)
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(member.accounts) { account in
                        AllMembersAccountCard(
                            account: account,
                            member: member,
                            isSelected: selectedAccount?.id == account.id
                        )
                        .onTapGesture {
                            selectedAccount = account
                            selectedMember = member
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// 统计卡片组件
struct SummaryCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// 所有成员视图中的账户卡片
struct AllMembersAccountCard: View {
    let account: Account
    let member: FamilyMember
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: accountTypeIcon(for: account.type))
                    .foregroundColor(accountTypeColor(for: account.type))
                
                Text(account.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Spacer()
            }
            
            Text(account.type.displayName)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("¥\(account.balance, specifier: "%.2f")")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.green)
            
            if let goal = account.goal, goal > 0 {
                ProgressView(value: account.balance, total: goal)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                
                Text("目标: ¥\(goal, specifier: "%.2f")")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
    
    private func accountTypeIcon(for type: AccountType) -> String {
        switch type {
        case .salary: return "creditcard.fill"
        case .bonus: return "gift.fill"
        case .welfare: return "gift.circle.fill"
        case .spending: return "cart.fill"
        case .dreamFund: return "star.fill"
        case .longTermFund: return "chart.line.uptrend.xyaxis"
        case .emergencyFund: return "exclamationmark.shield.fill"
        }
    }
    
    private func accountTypeColor(for type: AccountType) -> Color {
        switch type {
        case .salary: return .blue
        case .bonus: return .orange
        case .welfare: return .cyan
        case .spending: return .red
        case .dreamFund: return .purple
        case .longTermFund: return .green
        case .emergencyFund: return .red
        }
    }
}

// iPhone/竖屏模式
struct PhoneAccountsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddAccount = false
    @State private var showingTransfer = false
    @State private var selectedAccount: Account?
    
    var body: some View {
        NavigationView {
            List {
                // 成员选择器
                Section(header: Text("选择成员")) {
                    ForEach(familyBankManager.familyMembers) { member in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(member.name)
                                    .font(.headline)
                                Text(member.role.displayName)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if selectedMember?.id == member.id || (selectedMember == nil && familyBankManager.currentMember?.id == member.id) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedMember = member
                        }
                    }
                }
                
                // 账户列表
                if let member = selectedMember ?? familyBankManager.currentMember {
                    Section(header: Text("\(member.name)的账户")) {
                        if member.accounts.isEmpty {
                            Text("暂无账户")
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            ForEach(member.accounts) { account in
                                AccountRow(account: account)
                                    .onTapGesture {
                                        selectedAccount = account
                                    }
                            }
                        }
                    }
                }
            }
            .navigationTitle("账户管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddAccount = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddAccount) {
                AddAccountView { account in
                    if let member = selectedMember ?? familyBankManager.currentMember {
                        familyBankManager.addAccount(to: member, account: account)
                    }
                }
            }
            .sheet(isPresented: $showingTransfer) {
                if let account = selectedAccount,
                   let member = selectedMember ?? familyBankManager.currentMember {
                    TransferView(fromAccount: account, member: member)
                }
            }
        }
    }
}



// 账户列表项组件
struct AccountListItem: View {
    let account: Account
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Image(systemName: accountTypeIcon(for: account.type))
                .foregroundColor(accountTypeColor(for: account.type))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(.headline)
                
                Text(account.type.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("¥\(account.balance, specifier: "%.2f")")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                
                if let goal = account.goal, goal > 0 {
                    Text("目标: ¥\(goal, specifier: "%.2f")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
        )
    }
    
    private func accountTypeIcon(for type: AccountType) -> String {
        switch type {
        case .salary: return "creditcard.fill"
        case .bonus: return "gift.fill"
        case .welfare: return "gift.circle.fill"
        case .spending: return "cart.fill"
        case .dreamFund: return "star.fill"
        case .longTermFund: return "chart.line.uptrend.xyaxis"
        case .emergencyFund: return "exclamationmark.shield.fill"
        }
    }
    
    private func accountTypeColor(for type: AccountType) -> Color {
        switch type {
        case .salary: return .blue
        case .bonus: return .orange
        case .welfare: return .cyan
        case .spending: return .red
        case .dreamFund: return .purple
        case .longTermFund: return .green
        case .emergencyFund: return .red
        }
    }
}

// 账户行组件（用于iPhone）
struct AccountRow: View {
    let account: Account
    
    var body: some View {
        HStack {
            Image(systemName: accountTypeIcon(for: account.type))
                .foregroundColor(accountTypeColor(for: account.type))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(.headline)
                
                Text(account.type.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("¥\(account.balance, specifier: "%.2f")")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
    }
    
    private func accountTypeIcon(for type: AccountType) -> String {
        switch type {
        case .salary: return "creditcard.fill"
        case .bonus: return "gift.fill"
        case .welfare: return "gift.circle.fill"
        case .spending: return "cart.fill"
        case .dreamFund: return "star.fill"
        case .longTermFund: return "chart.line.uptrend.xyaxis"
        case .emergencyFund: return "exclamationmark.shield.fill"
        }
    }
    
    private func accountTypeColor(for type: AccountType) -> Color {
        switch type {
        case .salary: return .blue
        case .bonus: return .orange
        case .welfare: return .cyan
        case .spending: return .red
        case .dreamFund: return .purple
        case .longTermFund: return .green
        case .emergencyFund: return .red
        }
    }
}

// 账户详情视图
struct AccountDetailView: View {
    let account: Account
    let member: FamilyMember
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingTransfer = false
    @State private var showingTransactions = false
    
    var body: some View {
        VStack(spacing: 24) {
            // 账户余额
            VStack(spacing: 8) {
                Text("账户余额")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("¥\(account.balance, specifier: "%.2f")")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
            }
            
            // 账户信息
            VStack(spacing: 16) {
                HStack {
                    Text("账户名称")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(account.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("账户类型")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(account.type.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                if let goal = account.goal, goal > 0 {
                    HStack {
                        Text("目标金额")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("¥\(goal, specifier: "%.2f")")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    ProgressView(value: account.balance, total: goal)
                        .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            Spacer()
            
            // 操作按钮
            VStack(spacing: 12) {
                Button(action: { showingTransfer = true }) {
                    HStack {
                        Image(systemName: "arrow.left.arrow.right")
                        Text("转账")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                Button(action: { showingTransactions = true }) {
                    HStack {
                        Image(systemName: "list.bullet")
                        Text("查看交易")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .sheet(isPresented: $showingTransfer) {
            TransferView(fromAccount: account, member: member)
        }
        .sheet(isPresented: $showingTransactions) {
            TransactionsListView(account: account, member: member)
        }
    }
}

// 添加账户视图
struct AddAccountView: View {
    let onAdd: (Account) -> Void
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    @State private var accountName = ""
    @State private var accountType = AccountType.salary
    @State private var initialBalance = ""
    @State private var goal = ""
    @State private var description = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("账户信息")) {
                    TextField("账户名称", text: $accountName)
                    
                    Picker("账户类型", selection: $accountType) {
                        ForEach(familyBankManager.enabledAccountTypes, id: \.self) { type in
                            let meta = familyBankManager.accountTypeMeta(for: type)
                            HStack {
                                Image(systemName: meta.icon)
                                Text(meta.name)
                            }.tag(type)
                        }
                    }
                    
                    TextField("初始余额", text: $initialBalance)
                        .keyboardType(.decimalPad)
                    
                    TextField("目标金额（可选）", text: $goal)
                        .keyboardType(.decimalPad)
                    
                    TextField("描述（可选）", text: $description)
                }
            }
            .navigationTitle("添加账户")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        let account = Account(
                            name: accountName,
                            type: accountType,
                            initialBalance: Double(initialBalance) ?? 0.0,
                            goal: Double(goal),
                            description: description
                        )
                        onAdd(account)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(accountName.isEmpty)
                }
            }
        }
    }
}

// 转账视图
struct TransferView: View {
    let fromAccount: Account?
    let member: FamilyMember?
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedToAccount: Account?
    @State private var amount = ""
    @State private var description = ""
    
    private var availableAccounts: [Account] {
        member?.accounts.filter { $0.id != (fromAccount?.id) } ?? []
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("转账信息")) {
                    HStack {
                        Text("从账户:")
                        Spacer()
                        Text(fromAccount?.name ?? "选择账户")
                            .foregroundColor(.secondary)
                    }
                    
                    Picker("到账户", selection: $selectedToAccount) {
                        Text("选择账户").tag(nil as Account?)
                        ForEach(availableAccounts) { account in
                            Text(account.name).tag(account as Account?)
                        }
                    }
                    
                    TextField("转账金额", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    TextField("转账说明", text: $description)
                }
                
                if let toAccount = selectedToAccount,
                   let transferAmount = Double(amount),
                   transferAmount > 0 {
                    Section(header: Text("转账预览")) {
                        HStack {
                            Text("从")
                            Text(fromAccount?.name ?? "账户")
                            Text("转账")
                            Text("¥\(transferAmount, specifier: "%.2f")")
                            Text("到")
                            Text(toAccount.name)
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("转账")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("确认转账") {
                        if let toAccount = selectedToAccount,
                           let transferAmount = Double(amount),
                           transferAmount > 0 {
                            guard let memberToUse = member ?? familyBankManager.currentMember ?? familyBankManager.familyMembers.first,
                                  let fromAccountToUse = (fromAccount ?? memberToUse.accounts.first) else { return }
                            
                            familyBankManager.transferFunds(
                                from: fromAccountToUse,
                                to: toAccount,
                                amount: transferAmount,
                                description: description.isEmpty ? "转账" : description,
                                member: memberToUse
                            )
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(selectedToAccount == nil || Double(amount) == nil || Double(amount) ?? 0 <= 0)
                }
            }
        }
    }
}

// 交易记录列表视图
struct TransactionsListView: View {
    let account: Account
    let member: FamilyMember
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(account.transactions.sorted(by: { $0.date > $1.date })) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
            .navigationTitle("\(account.name) - 交易记录")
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
    AccountsView()
        .environmentObject(FamilyBankManager())
} 