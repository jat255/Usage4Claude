//
//  AccountData.swift
//  Usage4Claude
//
//  Created by Claude Code on 2026-01-02.
//  Copyright © 2026 f-is-h. All rights reserved.
//

import Foundation

// MARK: - Account Slot

/// 账户槽位标识符
enum AccountSlot: String, CaseIterable, Codable {
    /// 主账户
    case primary = "primary"
    /// 次账户
    case secondary = "secondary"

    /// 默认账户名称
    var defaultName: String {
        switch self {
        case .primary:
            return "Account 1"
        case .secondary:
            return "Account 2"
        }
    }

    /// 默认标识符
    var defaultIdentifier: String {
        switch self {
        case .primary:
            return "1"
        case .secondary:
            return "2"
        }
    }
}

// MARK: - Account Data

/// 账户数据模型
struct AccountData: Codable, Identifiable, Equatable {
    /// 账户唯一标识
    let id: UUID
    /// 账户昵称（用户自定义）
    var nickname: String
    /// 账户标识符（单字符或表情符号，用于菜单栏图标）
    var identifier: String
    /// 会话密钥（敏感信息，存储在Keychain）
    var sessionKey: String
    /// 组织ID
    var organizationId: String
    /// 是否启用此账户
    var isEnabled: Bool

    /// 是否具有有效凭证
    var hasValidCredentials: Bool {
        !sessionKey.isEmpty && !organizationId.isEmpty
    }

    /// 初始化账户数据
    init(
        id: UUID = UUID(),
        nickname: String,
        identifier: String,
        sessionKey: String = "",
        organizationId: String = "",
        isEnabled: Bool = true
    ) {
        self.id = id
        self.nickname = nickname
        self.identifier = identifier
        self.sessionKey = sessionKey
        self.organizationId = organizationId
        self.isEnabled = isEnabled
    }

    /// 创建默认账户
    static func defaultAccount(for slot: AccountSlot) -> AccountData {
        return AccountData(
            nickname: slot.defaultName,
            identifier: slot.defaultIdentifier,
            sessionKey: "",
            organizationId: "",
            isEnabled: slot == .primary
        )
    }
}
