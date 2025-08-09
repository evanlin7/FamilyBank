import Foundation

enum CloudSyncConfig {
    #if DEBUG
    // 调试版默认关闭 iCloud，避免无权限真机崩溃
    static let isEnabled: Bool = false
    #else
    // 发布版开启（需要在签名中启用 iCloud 权限）
    static let isEnabled: Bool = true
    #endif
}


