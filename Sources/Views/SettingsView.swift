import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var showingAddMember = false
    @State private var showingEditMember = false
    @State private var selectedMember: FamilyMember?
    @State private var showingResetAlert = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 家庭成员管理
                familyMembersSection
                
                // 应用设置
                appSettingsSection
                
                // 数据管理
                dataManagementSection
                
                // 关于
                aboutSection
            }
            .padding()
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddMember) {
                AddMemberView { member in
                    familyBankManager.addMember(member)
                }
            }
            .sheet(isPresented: $showingEditMember) {
                if let member = selectedMember {
                    EditMemberView(member: member) { updatedMember in
                        familyBankManager.updateMember(updatedMember)
                    }
                }
            }
            .alert("确认重置", isPresented: $showingResetAlert) {
                Button("取消", role: .cancel) { }
                Button("重置", role: .destructive) {
                    resetAllData()
                }
            } message: {
            Text("这将删除所有数据，包括家庭成员、账户、任务和交易记录。此操作无法撤销。")
        }
    }
    
    private var familyMembersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "person.2")
                    .foregroundColor(.blue)
                Text("家庭成员")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(familyBankManager.familyMembers) { member in
                    MemberSettingsRow(member: member, onEdit: {
                        selectedMember = member
                        showingEditMember = true
                    }, onDelete: {
                        familyBankManager.deleteMember(member)
                    })
                }
                
                Button(action: { showingAddMember = true }) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("添加家庭成员")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var appSettingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "gear")
                    .foregroundColor(.gray)
                Text("应用设置")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
                NavigationLink(destination: AccountTypesSettingsView()) {
                    HStack {
                        Image(systemName: "creditcard")
                            .foregroundColor(.green)
                        Text("账户类型设置")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                }
                
                NavigationLink(destination: TaskCategoriesSettingsView()) {
                    HStack {
                        Image(systemName: "square.grid.2x2")
                            .foregroundColor(.orange)
                        Text("任务类别设置")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                }
                
                NavigationLink(destination: TransactionCategoriesSettingsView()) {
                    HStack {
                        Image(systemName: "list.bullet")
                            .foregroundColor(.purple)
                        Text("交易类别设置")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var dataManagementSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "externaldrive")
                    .foregroundColor(.blue)
                Text("数据管理")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
                NavigationLink(destination: CloudSyncSettingsView()) {
                    HStack {
                        Image(systemName: "icloud")
                            .foregroundColor(.blue)
                        Text("iCloud 同步")
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                }
                Button(action: { exportData() }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("导出数据")
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                Button(action: { familyBankManager.loadSampleData() }) {
                    HStack {
                        Image(systemName: "tray.and.arrow.down.fill")
                        Text("加载示例数据")
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }

                Button(action: { showingResetAlert = true }) {
                    HStack {
                        Image(systemName: "trash")
                        Text("重置所有数据")
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
                Text("关于")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                    Text("版本")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(10)
                
                HStack {
                    Image(systemName: "heart")
                        .foregroundColor(.red)
                    Text("家庭银行")
                    Spacer()
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func exportData() {
        // 导出数据的实现
        print("导出数据功能")
    }
    
    private func resetAllData() {
        // 清除所有数据并重新初始化
        UserDefaults.standard.removeObject(forKey: "FamilyMembers")
        UserDefaults.standard.removeObject(forKey: "TaskTemplates")
        familyBankManager.familyMembers.removeAll()
        familyBankManager.taskTemplates.removeAll()
        // 重新初始化默认数据
        familyBankManager.setupDefaultFamily()
        familyBankManager.setupDefaultTaskTemplates()
    }
}

struct CloudSyncSettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var isSyncing = false
    @State private var lastSyncText: String = ""
    @State private var alert: String?
    
    var body: some View {
        List {
            Section(footer: Text(lastSyncText).font(.footnote).foregroundColor(.secondary)) {
                Button {
                    requestICloudIfNeeded()
                } label: {
                    HStack {
                        Image(systemName: "person.crop.circle.badge.icloud")
                        Text("检测 iCloud 账号状态")
                    }
                }
                Button {
                    isSyncing = true
                    familyBankManager.performManualCloudUpload { success in
                        isSyncing = false
                        alert = success ? "已上传到 iCloud" : "上传失败，请稍后再试"
                        updateLastSync()
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.up.icloud")
                        Text(isSyncing ? "正在上传…" : "立即上传到 iCloud")
                    }
                }
                .disabled(isSyncing)
                
                Button {
                    isSyncing = true
                    familyBankManager.performManualCloudDownload { success in
                        isSyncing = false
                        alert = success ? "已从 iCloud 拉取" : "拉取失败，请稍后再试"
                        updateLastSync()
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.down.icloud")
                        Text(isSyncing ? "正在拉取…" : "从 iCloud 拉取")
                    }
                }
                .disabled(isSyncing)
            }
            
            Section(header: Text("说明")) {
                Text("使用同一 Apple ID 的设备上，点击上传后，其它设备点击拉取即可同步。数据存储在你的 iCloud 私有数据库，仅你可见。")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("iCloud 同步")
        .onAppear { updateLastSync() }
        .alert(item: Binding(get: {
            alert.map { LocalAlert(id: UUID(), message: $0) }
        }, set: { _ in alert = nil })) { alert in
            Alert(title: Text(alert.message))
        }
    }
    
    private func requestICloudIfNeeded() {
        let service = CloudSyncService()
        service.accountStatus { status in
            DispatchQueue.main.async {
                switch status {
                case .available:
                    alert = "iCloud 可用，已登录。"
                case .noAccount:
                    alert = "未登录 iCloud，请在系统设置登录 Apple ID。"
                case .restricted:
                    alert = "此设备的 iCloud 受限制。"
                case .couldNotDetermine:
                    alert = "无法确定 iCloud 状态，请稍后再试。"
                @unknown default:
                    alert = "未知的 iCloud 状态。"
                }
            }
        }
    }
    
    private func updateLastSync() {
        let ts = UserDefaults.standard.double(forKey: "LastLocalUpdate")
        if ts > 0 {
            let date = Date(timeIntervalSince1970: ts)
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd HH:mm"
            lastSyncText = "上次本地更新时间：\(f.string(from: date))"
        } else {
            lastSyncText = "尚无同步记录"
        }
    }
    
    struct LocalAlert: Identifiable { let id: UUID; let message: String }
}

// 通用图片缩放
extension UIImage {
    func resized(maxDimension: CGFloat = 512) -> UIImage {
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension else { return self }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

struct MemberSettingsRow: View {
    let member: FamilyMember
    let onEdit: () -> Void
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            if let data = member.avatarData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
            } else {
            Image(systemName: member.avatar)
                .foregroundColor(.blue)
                .font(.title2)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.headline)
                
                Text("\(member.age)岁 · \(member.role.displayName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 16) {
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
                }
                if let onDelete = onDelete {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddMemberView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var age = ""
    @State private var selectedRole: FamilyRole = .child
    @State private var selectedAvatar: String = "person.circle.fill"
    @State private var avatarImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var showCameraUnavailableAlert = false
    
    let onAdd: (FamilyMember) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("姓名", text: $name)
                    
                    TextField("年龄", text: $age)
                        .keyboardType(.numberPad)
                    
                    Picker("角色", selection: $selectedRole) {
                        ForEach(FamilyRole.allCases, id: \.self) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                }

                Section(header: Text("头像")) {
                    HStack(spacing: 16) {
                        Group {
                            if let img = avatarImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: selectedAvatar)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.blue)
                            }
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.gray.opacity(0.2)))

                        Spacer()

                        Menu {
                            Button("从相册选择") { imageSource = .photoLibrary; showImagePicker = true }
                            Button("拍照") {
                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                    imageSource = .camera; showImagePicker = true
                                } else {
                                    showCameraUnavailableAlert = true
                                }
                            }
                        } label: {
                            Label("选择头像", systemImage: "photo.on.rectangle")
                        }
                    }
                }
            }
            .navigationTitle("添加成员")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        if let ageInt = Int(age), !name.isEmpty {
                            var member = FamilyMember(name: name, age: ageInt, role: selectedRole)
                            member.avatar = selectedAvatar
                            if let img = avatarImage?.resized(maxDimension: 512), let data = img.jpegData(compressionQuality: 0.9) {
                                member.avatarData = data
                            }
                            onAdd(member)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(name.isEmpty || age.isEmpty)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(sourceType: imageSource, selectedImage: $avatarImage)
            }
            .alert("该设备不支持相机", isPresented: $showCameraUnavailableAlert) {
                Button("好", role: .cancel) {}
            }
        }
    }
}

struct EditMemberView: View {
    let member: FamilyMember
    @Environment(\.presentationMode) var presentationMode
    @State private var name: String
    @State private var age: String
    @State private var selectedRole: FamilyRole
    @State private var selectedAvatar: String
    @State private var avatarImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var showCameraUnavailableAlert = false
    
    let onSave: (FamilyMember) -> Void
    
    init(member: FamilyMember, onSave: @escaping (FamilyMember) -> Void) {
        self.member = member
        self.onSave = onSave
        self._name = State(initialValue: member.name)
        self._age = State(initialValue: String(member.age))
        self._selectedRole = State(initialValue: member.role)
        self._selectedAvatar = State(initialValue: member.avatar)
        self._avatarImage = State(initialValue: member.avatarData.flatMap { UIImage(data: $0) })
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("姓名", text: $name)
                    
                    TextField("年龄", text: $age)
                        .keyboardType(.numberPad)
                    
                    Picker("角色", selection: $selectedRole) {
                        ForEach(FamilyRole.allCases, id: \.self) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                }

                Section(header: Text("头像")) {
                    HStack(spacing: 16) {
                        Group {
                            if let img = avatarImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: selectedAvatar)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.blue)
                            }
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.gray.opacity(0.2)))

                        Spacer()

                        Menu {
                            Button("从相册选择") { imageSource = .photoLibrary; showImagePicker = true }
                            Button("拍照") {
                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                    imageSource = .camera; showImagePicker = true
                                } else {
                                    showCameraUnavailableAlert = true
                                }
                            }
                            if avatarImage != nil { Button("移除照片") { avatarImage = nil } }
                        } label: {
                            Label("选择头像", systemImage: "photo.on.rectangle")
                        }
                    }
                }
            }
            .navigationTitle("编辑成员")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        if let ageInt = Int(age), !name.isEmpty {
                            var updatedMember = member
                            updatedMember.name = name
                            updatedMember.age = ageInt
                            updatedMember.role = selectedRole
                            updatedMember.avatar = selectedAvatar
                            if let img = avatarImage?.resized(maxDimension: 512), let data = img.jpegData(compressionQuality: 0.9) {
                                updatedMember.avatarData = data
                            } else {
                                updatedMember.avatarData = nil
                            }
                            onSave(updatedMember)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(name.isEmpty || age.isEmpty)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(sourceType: imageSource, selectedImage: $avatarImage)
            }
            .alert("该设备不支持相机", isPresented: $showCameraUnavailableAlert) {
                Button("好", role: .cancel) {}
            }
        }
    }
}

// 头像选择网格（保留：若用户不选照片，可选图标）
struct AvatarGrid: View {
    @Binding var selected: String
    private let icons: [String] = [
        "person.circle.fill","person.fill","figure.walk","heart.circle.fill","star.circle.fill",
        "bolt.circle.fill","sun.max.circle.fill","leaf.circle.fill","flame.circle.fill","book.circle.fill"
    ]
    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 12), count: 5)
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(icons, id: \.self) { icon in
                Image(systemName: icon)
                    .font(.title2)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(8)
                    .background(selected == icon ? Color.blue.opacity(0.15) : Color(.systemGray6))
                    .foregroundColor(selected == icon ? .blue : .primary)
                    .cornerRadius(8)
                    .onTapGesture { selected = icon }
            }
        }
    }
}

// UIKit 封装：系统相册/相机选择
struct ImagePicker: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIImagePickerController
    let sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
                parent.selectedImage = img
            }
            picker.dismiss(animated: true)
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

struct AccountTypesSettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var name = ""
    @State private var icon = "creditcard.fill"
    @State private var color = "blue"
    
    var body: some View {
        List {
            Section(header: Text("新增")) {
                HStack {
                    TextField("名称", text: $name)
                    TextField("图标", text: $icon)
                    TextField("颜色", text: $color)
                    Button("添加") {
                        guard !name.isEmpty else { return }
                        familyBankManager.addAccountType(name: name, icon: icon, color: color)
                        name = ""; icon = "creditcard.fill"; color = "blue"
                    }
                }
            }
            
            Section(header: Text("账户类型")) {
                ForEach(familyBankManager.accountTypeSettings) { item in
                    EditableRow(name: item.name, icon: item.icon, color: item.color, isEnabled: item.isEnabled) { newName, newIcon, newColor, enabled in
                        var updated = item
                        updated.name = newName
                        updated.icon = newIcon
                        updated.color = newColor
                        updated.isEnabled = enabled
                        familyBankManager.updateAccountType(updated)
                    }
                }
                .onDelete(perform: familyBankManager.deleteAccountTypes)
            }
        }
        .navigationTitle("账户类型")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TaskCategoriesSettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var name = ""
    @State private var icon = "star.circle.fill"
    @State private var color = "blue"
    
    var body: some View {
        List {
            Section(header: Text("新增")) {
                HStack {
                    TextField("名称", text: $name)
                    TextField("图标", text: $icon)
                    TextField("颜色", text: $color)
                    Button("添加") {
                        guard !name.isEmpty else { return }
                        familyBankManager.addTaskCategory(name: name, icon: icon, color: color)
                        name = ""; icon = "star.circle.fill"; color = "blue"
                    }
                }
            }
            
            Section(header: Text("任务类别")) {
                ForEach(familyBankManager.taskCategorySettings) { item in
                    EditableRow(name: item.name, icon: item.icon, color: item.color, isEnabled: item.isEnabled) { newName, newIcon, newColor, enabled in
                        var updated = item
                        updated.name = newName
                        updated.icon = newIcon
                        updated.color = newColor
                        updated.isEnabled = enabled
                        familyBankManager.updateTaskCategory(updated)
                    }
                }
                .onDelete(perform: familyBankManager.deleteTaskCategories)
            }
        }
        .navigationTitle("任务类别")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TransactionCategoriesSettingsView: View {
    @EnvironmentObject var familyBankManager: FamilyBankManager
    @State private var name = ""
    @State private var icon = "list.bullet"
    @State private var color = "green"
    
    var body: some View {
        List {
            Section(header: Text("新增")) {
                    HStack {
                    TextField("名称", text: $name)
                    TextField("图标", text: $icon)
                    TextField("颜色", text: $color)
                    Button("添加") {
                        guard !name.isEmpty else { return }
                        familyBankManager.addTransactionCategory(name: name, icon: icon, color: color)
                        name = ""; icon = "list.bullet"; color = "green"
                    }
                }
            }
            
            Section(header: Text("交易类别")) {
                ForEach(familyBankManager.transactionCategorySettings) { item in
                    EditableRow(name: item.name, icon: item.icon, color: item.color, isEnabled: item.isEnabled) { newName, newIcon, newColor, enabled in
                        var updated = item
                        updated.name = newName
                        updated.icon = newIcon
                        updated.color = newColor
                        updated.isEnabled = enabled
                        familyBankManager.updateTransactionCategory(updated)
                    }
                }
                .onDelete(perform: familyBankManager.deleteTransactionCategories)
            }
        }
        .navigationTitle("交易类别")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 可编辑通用行
struct EditableRow: View {
    @State var name: String
    @State var icon: String
    @State var color: String
    @State var isEnabled: Bool
    var onSave: (String, String, String, Bool) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(Color(color))
                TextField("名称", text: $name)
                TextField("图标", text: $icon)
                    .frame(maxWidth: 140)
                TextField("颜色", text: $color)
                    .frame(maxWidth: 100)
                Toggle("启用", isOn: $isEnabled)
                    .labelsHidden()
                Button("保存") { onSave(name, icon, color, isEnabled) }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(FamilyBankManager())
} 