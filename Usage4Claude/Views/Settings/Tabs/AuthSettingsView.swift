//
//  AuthSettingsView.swift
//  Usage4Claude
//
//  Created by Claude Code on 2025-12-02.
//  Copyright © 2025 f-is-h. All rights reserved.
//

import SwiftUI

/// 认证设置页面
/// 使用卡片式布局，用于配置多账户的 Session Key
struct AuthSettingsView: View {
    @ObservedObject private var settings = UserSettings.shared
    @State private var showCopiedAlert = false

    // 主账户状态
    @State private var primaryAccount: AccountData = UserSettings.shared.getPrimaryAccount()
    @State private var primaryShowPassword = false

    // 次账户状态
    @State private var secondaryAccount: AccountData = UserSettings.shared.getSecondaryAccount()
    @State private var secondaryShowPassword = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 主账户卡片
                accountCard(
                    slot: .primary,
                    account: $primaryAccount,
                    showPassword: $primaryShowPassword
                )

                // 次账户卡片
                accountCard(
                    slot: .secondary,
                    account: $secondaryAccount,
                    showPassword: $secondaryShowPassword
                )

                // 设置说明卡片（共享）
                instructionsCard()
            }
            .padding()
        }
        .onAppear {
            loadAccounts()
        }
    }

    /// 加载账户数据
    private func loadAccounts() {
        primaryAccount = settings.getPrimaryAccount()
        secondaryAccount = settings.getSecondaryAccount()
    }

    /// 单个账户配置卡片
    private func accountCard(
        slot: AccountSlot,
        account: Binding<AccountData>,
        showPassword: Binding<Bool>
    ) -> some View {
        SettingCard(
            icon: slot == .primary ? "person.fill" : "person.badge.plus",
            iconColor: slot == .primary ? .blue : .purple,
            title: slot.defaultName,
            hint: ""
        ) {
            VStack(alignment: .leading, spacing: 16) {
                // 昵称
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nickname:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    TextField("My Account", text: account.nickname)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: account.wrappedValue.nickname) { _ in
                            saveAccount(account.wrappedValue, to: slot)
                        }
                }

                // 标识符
                VStack(alignment: .leading, spacing: 8) {
                    Text("Identifier (Single character or emoji):")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    HStack {
                        TextField("1", text: account.identifier)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 60)
                            .multilineTextAlignment(.center)
                            .onChange(of: account.wrappedValue.identifier) { newValue in
                                // 限制为1个字符
                                if newValue.count > 1 {
                                    account.wrappedValue.identifier = String(newValue.prefix(1))
                                }
                                saveAccount(account.wrappedValue, to: slot)
                            }
                        Text("Shown in menu bar icon")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Divider()

                // Session Key
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "key.fill")
                            .foregroundColor(.red)
                            .font(.subheadline)
                        Text(L.SettingsAuth.sessionKeyLabel)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    HStack {
                        if showPassword.wrappedValue {
                            TextField(L.SettingsAuth.sessionKeyPlaceholder, text: account.sessionKey)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(.body, design: .monospaced))
                                .onChange(of: account.wrappedValue.sessionKey) { _ in
                                    saveAccount(account.wrappedValue, to: slot)
                                }
                        } else {
                            SecureField(L.SettingsAuth.sessionKeyPlaceholder, text: account.sessionKey)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(.body, design: .monospaced))
                                .onChange(of: account.wrappedValue.sessionKey) { _ in
                                    saveAccount(account.wrappedValue, to: slot)
                                }
                        }

                        Button(action: {
                            showPassword.wrappedValue.toggle()
                        }) {
                            Image(systemName: showPassword.wrappedValue ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        .help(showPassword.wrappedValue ? L.SettingsAuth.hidePassword : L.SettingsAuth.showPassword)
                    }

                    // 验证状态
                    if !account.wrappedValue.sessionKey.isEmpty {
                        if settings.isValidSessionKey(account.wrappedValue.sessionKey) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                                Text(L.Welcome.validFormat)
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                                Text(L.Welcome.invalidFormat)
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }

                // Organization ID (自动获取，只读)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Organization ID:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(account.wrappedValue.organizationId.isEmpty ? "Auto-fetched when session key is valid" : account.wrappedValue.organizationId)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }

                Divider()

                // 启用/禁用切换
                Toggle("Enable this account", isOn: account.isEnabled)
                    .onChange(of: account.wrappedValue.isEnabled) { _ in
                        saveAccount(account.wrappedValue, to: slot)
                    }

                // 配置状态
                HStack(spacing: 8) {
                    Image(systemName: account.wrappedValue.hasValidCredentials ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundColor(account.wrappedValue.hasValidCredentials ? .green : .orange)
                    Text(account.wrappedValue.hasValidCredentials ? "Configured" : "Not Configured")
                        .font(.caption)
                        .foregroundColor(account.wrappedValue.hasValidCredentials ? .green : .orange)
                }
            }
        }
    }

    /// 保存账户数据
    private func saveAccount(_ account: AccountData, to slot: AccountSlot) {
        print("🔧 Saving account (\(slot.rawValue)): sessionKey=\(account.sessionKey.isEmpty ? "empty" : "set"), orgId=\(account.organizationId.isEmpty ? "empty" : account.organizationId), isEnabled=\(account.isEnabled)")
        settings.saveAccount(account, to: slot)

        // 如果 session key 有效但 organization ID 为空，自动获取
        if settings.isValidSessionKey(account.sessionKey) && account.organizationId.isEmpty {
            print("🌐 Auto-fetching Organization ID for \(slot.rawValue)")
            fetchOrganizationId(for: slot, sessionKey: account.sessionKey)
        }
    }

    /// 设置说明卡片（共享）
    private func instructionsCard() -> some View {
        VStack(spacing: 16) {
            // How To 卡片
            SettingCard(
                icon: "book.fill",
                iconColor: .blue,
                title: L.SettingsAuth.howToTitle,
                hint: ""
            ) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L.SettingsAuth.step1)
                        .font(.subheadline)
                    Text(L.SettingsAuth.step2)
                        .font(.subheadline)
                    Text(L.SettingsAuth.step3)
                        .font(.subheadline)
                    Text(L.SettingsAuth.step4)
                        .font(.subheadline)
                    Text(L.SettingsAuth.step5)
                        .font(.subheadline)
                    Text(L.SettingsAuth.step6)
                        .font(.subheadline)

                    Button(action: {
                        if let url = URL(string: "https://claude.ai/settings/usage") {
                            NSWorkspace.shared.open(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "safari")
                            Text(L.SettingsAuth.openBrowser)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)
                }
            }

            // 诊断卡片
            SettingCard(
                icon: "stethoscope",
                iconColor: .blue,
                title: L.Diagnostic.sectionTitle,
                hint: ""
            ) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L.Diagnostic.sectionDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    // 诊断组件
                    DiagnosticsView()
                        .padding(.top, 4)
                }
            }
        }
    }

    // MARK: - Private Methods

    /// 获取 Organization ID（后台自动执行，无UI反馈）
    /// - Parameters:
    ///   - slot: 账户槽位（主账户或次账户）
    ///   - sessionKey: 会话密钥
    private func fetchOrganizationId(for slot: AccountSlot, sessionKey: String) {
        // 调用 API 获取 organizations
        let apiService = ClaudeAPIService()
        print("📡 Fetching organizations for \(slot.rawValue)")
        apiService.fetchOrganizations(sessionKey: sessionKey) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let organizations):
                    print("✅ Fetched \(organizations.count) organizations for \(slot.rawValue)")
                    if let firstOrg = organizations.first {
                        print("✅ Setting Organization ID: \(firstOrg.uuid) for \(slot.rawValue)")
                        // 获取当前账户数据
                        var account = slot == .primary ? settings.getPrimaryAccount() : settings.getSecondaryAccount()

                        // 更新 Organization ID
                        account.organizationId = firstOrg.uuid

                        // 保存到设置
                        settings.saveAccount(account, to: slot)
                        print("✅ Organization ID saved for \(slot.rawValue)")

                        // 刷新本地状态
                        loadAccounts()
                    } else {
                        print("⚠️ No organizations found for \(slot.rawValue)")
                    }
                case .failure(let error):
                    print("❌ Failed to fetch organizations for \(slot.rawValue): \(error.localizedDescription)")
                }
            }
        }
    }
}

/// 关于页面
/// 显示应用信息、版本号和相关链接
