import SwiftUI

@main
struct FamilyBankApp: App {
    @StateObject private var familyBankManager = FamilyBankManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(familyBankManager)
        }
    }
} 