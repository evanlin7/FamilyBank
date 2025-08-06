# 家庭银行 - 财商训练应用

这是一个专为家庭设计的财商训练iOS应用，帮助家长和孩子一起学习财务管理知识。

## 功能特性

### 🏠 家庭管理
- 支持多个家庭成员
- 不同角色（家长/孩子）的权限管理
- 个性化账户设置

### 💰 账户管理
- 多种账户类型：工资账户、奖金账户、消费账户、梦想基金等
- 实时余额显示
- 目标设定和进度跟踪
- 账户间转账功能

### 📋 任务系统
- 日常任务、周任务、月任务、特殊任务
- 任务奖励机制
- 任务完成状态跟踪
- 奖励自动发放到指定账户
- **任务模版功能**：预设常见任务和奖励金额，支持一键发布和批量发布

### 💳 交易记录
- 详细的收支记录
- 多种交易类别
- 月度收支统计
- 交易历史查询

### 📊 数据统计
- 总资产概览
- 月度收支分析
- 账户余额统计
- 任务完成情况

## 技术栈

- **开发语言**: Swift 5.0
- **UI框架**: SwiftUI
- **最低支持版本**: iOS 15.0
- **架构模式**: MVVM
- **数据存储**: UserDefaults (本地存储)

## 项目结构

```
family_bank/
├── Sources/
│   ├── FamilyBankApp.swift          # 应用入口
│   ├── Info.plist                   # 应用配置
│   ├── Models/                      # 数据模型
│   │   ├── FamilyMember.swift       # 家庭成员模型
│   │   ├── Account.swift           # 账户模型
│   │   ├── Transaction.swift       # 交易模型
│   │   ├── Task.swift              # 任务模型
│   │   └── TaskTemplate.swift      # 任务模版模型
│   ├── ViewModels/                  # 视图模型
│   │   └── FamilyBankManager.swift # 核心业务逻辑
│   └── Views/                       # 用户界面
│       ├── ContentView.swift        # 主界面
│       ├── DashboardView.swift      # 仪表板
│       ├── AccountsView.swift       # 账户管理
│       ├── TasksView.swift          # 任务管理
│       ├── TaskTemplatesView.swift  # 任务模版管理
│       ├── TransactionsView.swift   # 交易记录
│       └── SettingsView.swift       # 设置页面
├── Resources/                       # 资源文件
│   └── Assets.xcassets/            # 图片资源
├── project.yml                     # XcodeGen配置
└── README.md                       # 项目说明
```

## 安装和运行

### 前置要求

- macOS 12.0 或更高版本
- Xcode 15.0 或更高版本
- iOS 15.0 或更高版本的模拟器或设备

### 安装步骤

1. **克隆项目**
   ```bash
   git clone <repository-url>
   cd family_bank
   ```

2. **生成Xcode项目**
   ```bash
   xcodegen generate
   ```

3. **打开项目**
   ```bash
   open FamilyBank.xcodeproj
   ```

4. **选择目标设备**
   - 在Xcode中选择iOS模拟器（推荐iPhone 16）
   - 或者连接真实的iOS设备

5. **运行项目**
   - 点击Xcode中的运行按钮（⌘+R）
   - 或者使用命令行：
     ```bash
     xcodebuild -project FamilyBank.xcodeproj -scheme FamilyBank -destination 'platform=iOS Simulator,name=iPhone 16' build
     ```

### 命令行构建

```bash
# 构建项目
xcodebuild -project FamilyBank.xcodeproj -scheme FamilyBank -destination 'platform=iOS Simulator,name=iPhone 16' build

# 清理构建文件
xcodebuild clean -project FamilyBank.xcodeproj -scheme FamilyBank
```

## 使用说明

### 首次启动
1. 应用会自动创建默认的家庭成员（爸爸、小明、小红）
2. 每个成员都有预设的账户和初始余额
3. 可以立即开始使用各项功能

### 主要功能

#### 首页（仪表板）
- 查看家庭成员列表
- 显示总资产概览
- 查看月度收支统计
- 快速访问账户、任务和交易

#### 账户管理
- 查看所有账户余额
- 添加新账户
- 设置账户目标
- 进行账户间转账

#### 任务管理
- 创建新任务
- 设置任务奖励
- 跟踪任务完成状态
- 查看任务统计
- **任务模版功能**：
  - 预设常见任务模版（学习、家务、运动、行为、理财、社交、创意等类别）
  - 一键发布单个任务模版
  - 批量发布多个任务模版
  - 自定义任务模版
  - 按类别筛选和搜索模版

#### 交易记录
- 记录收入和支出
- 查看交易历史
- 按类别筛选交易
- 搜索特定交易

#### 设置
- 管理家庭成员
- 查看应用信息
- 重置数据

## 开发说明

### 添加新功能
1. 在相应的Model文件中定义数据结构
2. 在FamilyBankManager中添加业务逻辑
3. 创建对应的View文件
4. 更新ContentView中的导航

### 数据持久化
- 所有数据使用UserDefaults存储
- 数据自动保存，无需手动操作
- 支持数据重置功能

### 本地化
- 应用支持中文界面
- 所有文本都使用中文显示
- 货币符号使用人民币（¥）

## 故障排除

### 常见问题

1. **编译错误**
   - 确保Xcode版本为15.0或更高
   - 检查iOS部署目标是否为15.0或更高
   - 清理构建文件后重新编译

2. **模拟器问题**
   - 确保模拟器已正确安装
   - 尝试重启Xcode和模拟器
   - 检查模拟器版本是否与Xcode兼容

3. **数据问题**
   - 应用数据存储在本地，卸载应用会丢失数据
   - 可以在设置中重置所有数据

### 调试技巧

- 使用Xcode的控制台查看日志输出
- 在FamilyBankManager中添加print语句进行调试
- 使用Xcode的断点功能调试代码

## 版本信息

- **当前版本**: 1.0.0
- **构建版本**: 1
- **最低iOS版本**: 15.0
- **开发语言**: 简体中文

## 许可证

本项目仅供学习和演示使用。

## 联系方式

如有问题或建议，请通过以下方式联系：
- 项目Issues页面
- 开发者邮箱

---

**注意**: 这是一个演示项目，不包含真实的金融功能。所有数据仅用于学习和演示目的。 