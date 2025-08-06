import SwiftUI

enum TransactionFilter: String, CaseIterable {
    case all = "全部"
    case income = "收入"
    case expense = "支出"
    case transfer = "转账"
    
    var displayName: String {
        return self.rawValue
    }
}

struct TransactionsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTransaction = false
    @State private var selectedFilter: TransactionFilter = .all
    @State private var searchText = ""
    
    var body: some View {
        if horizontalSizeClass == .regular {
            // iPad横屏模式
            iPadTransactionsView()
        } else {
            // iPhone/竖屏模式
            PhoneTransactionsView()
        }
    }
}

// iPad专用交易视图
struct iPadTransactionsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTransaction = false
    @State private var selectedFilter: TransactionFilter = .all
    @State private var searchText = ""
    @State private var selectedTransaction: Transaction?
    
    var body: some View {
        HStack(spacing: 0) {
            // 左侧面板
            VStack(spacing: 0) {
                // 成员选择器
                memberSelector
                    .padding()
                
                Divider()
                
                // 交易统计
                if let member = selectedMember ?? familyBankManager.currentMember {
                    transactionStatsSection(for: member)
                        .padding()
                    
                    Divider()
                }
                
                // 搜索和过滤器
                searchAndFilterSection
                    .padding()
                
                Divider()
                
                // 交易列表
                transactionsList
                    .padding(.horizontal)
                
                Spacer()
            }
            .frame(width: 400)
            .background(Color(.systemGray6))
            
            Divider()
            
            // 右侧详情面板
            if let transaction = selectedTransaction {
                TransactionDetailView(transaction: transaction)
            } else {
                // 空状态
                VStack {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    Text("选择一个交易查看详情")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("交易记录")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddTransaction = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddTransactionView { transaction, account in
                if let member = selectedMember ?? familyBankManager.currentMember {
                    familyBankManager.addTransaction(to: account, transaction: transaction, for: member)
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
                            selectedTransaction = nil
                        }
                }
            }
        }
    }
    
    private func transactionStatsSection(for member: FamilyMember) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("本月收入")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(familyBankManager.getMonthlyIncome(for: member), specifier: "%.2f")")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("本月支出")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥\(familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
            }
            
            HStack {
                Text("净收入")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                let netIncome = familyBankManager.getMonthlyIncome(for: member) - familyBankManager.getMonthlyExpense(for: member)
                Text("¥\(netIncome, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(netIncome >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private var searchAndFilterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 搜索框
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("搜索交易", text: $searchText)
            }
            .padding(8)
            .background(Color(.systemBackground))
            .cornerRadius(8)
            
            // 过滤器
            HStack(spacing: 8) {
                ForEach(TransactionFilter.allCases, id: \.self) { filter in
                    TransactionFilterChip(filter: filter, isSelected: selectedFilter == filter)
                        .onTapGesture {
                            selectedFilter = filter
                        }
                }
            }
        }
    }
    
    private var transactionsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("交易列表")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let member = selectedMember ?? familyBankManager.currentMember {
                let filteredTransactions = getFilteredTransactions(for: member)
                
                if filteredTransactions.isEmpty {
                    Text("暂无交易记录")
                        .foregroundColor(.secondary)
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(filteredTransactions) { transaction in
                                TransactionListItem(transaction: transaction, isSelected: selectedTransaction?.id == transaction.id)
                                    .onTapGesture {
                                        selectedTransaction = transaction
                                    }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func getFilteredTransactions(for member: FamilyMember) -> [Transaction] {
        let allTransactions = member.accounts.flatMap { $0.transactions }
        let sortedTransactions = allTransactions.sorted { $0.date > $1.date }
        
        let filteredByType = sortedTransactions.filter { transaction in
            switch selectedFilter {
            case .all:
                return true
            case .income:
                return transaction.type == .income
            case .expense:
                return transaction.type == .expense
            case .transfer:
                return transaction.type == .transfer
            }
        }
        
        if searchText.isEmpty {
            return filteredByType
        } else {
            return filteredByType.filter { transaction in
                transaction.description.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// 交易列表项
struct TransactionListItem: View {
    let transaction: Transaction
    let isSelected: Bool
    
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
        .padding()
        .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}

// 交易详情视图
struct TransactionDetailView: View {
    let transaction: Transaction
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 交易金额
                VStack(spacing: 8) {
                    Text("交易金额")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("\(transaction.type == .income ? "+" : "-")¥\(transaction.amount, specifier: "%.2f")")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(transaction.type == .income ? .green : .red)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // 交易信息
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("描述")
                            .font(.headline)
                        Spacer()
                        Text(transaction.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("类型")
                            .font(.headline)
                        Spacer()
                        Text(transaction.type.displayName)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("分类")
                            .font(.headline)
                        Spacer()
                        Text(transaction.category.displayName)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("日期")
                            .font(.headline)
                        Spacer()
                        Text(transaction.date, style: .date)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("时间")
                            .font(.headline)
                        Spacer()
                        Text(transaction.date, style: .time)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .padding()
        }
    }
}

// iPhone/竖屏模式交易视图
struct PhoneTransactionsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var selectedMember: FamilyMember?
    @State private var showingAddTransaction = false
    @State private var selectedFilter: TransactionFilter = .all
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // 成员选择器
                memberSelector
                
                if let member = selectedMember ?? familyBankManager.currentMember {
                    // 交易统计
                    transactionStatsSection(for: member)
                    
                    // 搜索和过滤器
                    searchAndFilterSection
                    
                    // 交易列表
                    transactionsList(for: member)
                }
            }
            .navigationTitle("交易记录")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTransaction = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView { transaction, account in
                    if let member = selectedMember ?? familyBankManager.currentMember {
                        familyBankManager.addTransaction(to: account, transaction: transaction, for: member)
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
    
    private func transactionStatsSection(for member: FamilyMember) -> some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("¥\(familyBankManager.getMonthlyIncome(for: member), specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Text("本月收入")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                Text("¥\(familyBankManager.getMonthlyExpense(for: member), specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                Text("本月支出")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                let netIncome = familyBankManager.getMonthlyIncome(for: member) - familyBankManager.getMonthlyExpense(for: member)
                Text("¥\(netIncome, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(netIncome >= 0 ? .green : .red)
                Text("净收入")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var searchAndFilterSection: some View {
        VStack(spacing: 12) {
            // 搜索框
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("搜索交易", text: $searchText)
            }
            .padding(8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .padding(.horizontal)
            
            // 过滤器
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TransactionFilter.allCases, id: \.self) { filter in
                        TransactionFilterChip(filter: filter, isSelected: selectedFilter == filter)
                            .onTapGesture {
                                selectedFilter = filter
                            }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func transactionsList(for member: FamilyMember) -> some View {
        let filteredTransactions = getFilteredTransactions(for: member)
        
        return ScrollView {
            LazyVStack(spacing: 12) {
                if filteredTransactions.isEmpty {
                    Text("暂无交易记录")
                        .foregroundColor(.secondary)
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                } else {
                    ForEach(filteredTransactions) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                }
            }
            .padding()
        }
    }
    
    private func getFilteredTransactions(for member: FamilyMember) -> [Transaction] {
        let allTransactions = member.accounts.flatMap { $0.transactions }
        let sortedTransactions = allTransactions.sorted { $0.date > $1.date }
        
        let filteredByType = sortedTransactions.filter { transaction in
            switch selectedFilter {
            case .all:
                return true
            case .income:
                return transaction.type == .income
            case .expense:
                return transaction.type == .expense
            case .transfer:
                return transaction.type == .transfer
            }
        }
        
        if searchText.isEmpty {
            return filteredByType
        } else {
            return filteredByType.filter { transaction in
                transaction.description.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

struct TransactionFilterChip: View {
    let filter: TransactionFilter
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

struct TransactionDetailRow: View {
    let transaction: Transaction
    let member: FamilyMember
    @State private var showingTransactionDetail = false
    
    var body: some View {
        HStack(spacing: 12) {
            // 交易类型图标
            Image(systemName: transaction.type.icon)
                .foregroundColor(transaction.type == .income ? .green : .red)
                .font(.title2)
                .frame(width: 30)
            
            // 交易信息
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                HStack {
                    Text(transaction.category.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let fromAccount = transaction.fromAccount {
                        Text("从 \(fromAccount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let toAccount = transaction.toAccount {
                        Text("到 \(toAccount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // 金额和时间
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(transaction.type == .income ? "+" : "-")¥\(transaction.amount, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                
                Text(transaction.date, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
        .onTapGesture {
            showingTransactionDetail = true
        }
        .sheet(isPresented: $showingTransactionDetail) {
            TransactionDetailView(transaction: transaction)
        }
    }
}

struct AddTransactionView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var amount = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: TransactionCategory = .food
    @State private var description = ""
    @State private var selectedAccount: Account?
    
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    let onAdd: (Transaction, Account) -> Void
    
    var availableAccounts: [Account] {
        guard let member = familyBankManager.currentMember else { return [] }
        return member.accounts
    }
    
    var availableCategories: [TransactionCategory] {
        switch selectedType {
        case .income:
            return [.salary, .bonus, .allowance, .gift, .reward]
        case .expense:
            return [.food, .clothing, .entertainment, .education, .transportation, .shopping, .penalty]
        case .transfer:
            return [.transfer, .investment, .saving]
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("交易信息")) {
                    TextField("金额", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    Picker("交易类型", selection: $selectedType) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                    
                    Picker("交易类别", selection: $selectedCategory) {
                        ForEach(availableCategories, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                    
                    TextField("交易描述", text: $description)
                }
                
                Section(header: Text("账户")) {
                    Picker("选择账户", selection: $selectedAccount) {
                        Text("选择账户").tag(nil as Account?)
                        ForEach(availableAccounts) { account in
                            Text(account.name).tag(account as Account?)
                        }
                    }
                }
            }
            .navigationTitle("添加交易")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        if let account = selectedAccount,
                           let transactionAmount = Double(amount),
                           transactionAmount > 0 {
                            let transaction = Transaction(
                                amount: transactionAmount,
                                type: selectedType,
                                category: selectedCategory,
                                description: description.isEmpty ? selectedCategory.displayName : description,
                                memberId: familyBankManager.currentMember?.id ?? UUID()
                            )
                            onAdd(transaction, account)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(selectedAccount == nil || Double(amount) == nil || Double(amount) ?? 0 <= 0)
                }
            }
            .onChange(of: selectedType) { _ in
                // 重置类别选择
                selectedCategory = availableCategories.first ?? .food
            }
        }
    }
}



#Preview {
    TransactionsView()
        .environmentObject(FamilyBankManager())
} 