import SwiftUI

struct ContentView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    
    var body: some View {
        TabView(selection: $familyBankManager.selectedTab) {
            NavigationView { DashboardView() }
                .navigationViewStyle(StackNavigationViewStyle())
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("首页")
                }
                .tag(0)
            
            NavigationView { AccountsView() }
                .navigationViewStyle(StackNavigationViewStyle())
                .tabItem {
                    Image(systemName: "creditcard.fill")
                    Text("账户")
                }
                .tag(1)
            
            NavigationView { TasksView() }
                .navigationViewStyle(StackNavigationViewStyle())
                .tabItem {
                    Image(systemName: "checklist")
                    Text("任务")
                }
                .tag(2)
            
            NavigationView { TransactionsView() }
                .navigationViewStyle(StackNavigationViewStyle())
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("交易")
                }
                .tag(3)
            
            NavigationView { SettingsView() }
                .navigationViewStyle(StackNavigationViewStyle())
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