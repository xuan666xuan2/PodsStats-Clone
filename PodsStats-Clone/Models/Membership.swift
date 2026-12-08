import Foundation
import SwiftUI

// MARK: - 会员等级
enum MembershipTier: Int, Codable, CaseIterable, Identifiable {
    case none = 0
    case cat1 = 1  // 小猫
    case cat2 = 2  // 中猫
    case cat3 = 3  // 大猫
    case cat4 = 4  // 超级猫
    case cat5 = 5  // 终极猫
    case cat6 = 6  // 传说猫
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .none: return "非会员"
        case .cat1: return "小猫会员"
        case .cat2: return "中猫会员"
        case .cat3: return "大猫会员"
        case .cat4: return "超级猫会员"
        case .cat5: return "终极猫会员"
        case .cat6: return "传说猫会员"
        }
    }
    
    var imageName: String {
        switch self {
        case .none: return ""
        case .cat1: return "MembershipCat1"
        case .cat2: return "MembershipCat2"
        case .cat3: return "MembershipCat3"
        case .cat4: return "MembershipCat4"
        case .cat5: return "MembershipCat5"
        case .cat6: return "MembershipCat6"
        }
    }
    
    var requiredHours: Double {
        switch self {
        case .none: return 0
        case .cat1: return 10
        case .cat2: return 50
        case .cat3: return 100
        case .cat4: return 200
        case .cat5: return 500
        case .cat6: return 1000
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .none: return [.gray.opacity(0.3)]
        case .cat1: return [.blue.opacity(0.6), .cyan.opacity(0.6)]
        case .cat2: return [.green.opacity(0.6), .mint.opacity(0.6)]
        case .cat3: return [.orange.opacity(0.6), .yellow.opacity(0.6)]
        case .cat4: return [.purple.opacity(0.6), .pink.opacity(0.6)]
        case .cat5: return [.red.opacity(0.6), .orange.opacity(0.6)]
        case .cat6: return [.init(hex: "FFD700")!, .init(hex: "FFA500")!]
        }
    }
}

// MARK: - 会员状态
struct MembershipStatus: Codable {
    var isMember: Bool
    var tier: MembershipTier
    var expiresAt: Date?
    var isLifetime: Bool
    var totalWearHours: Double
    var unlockedFeatures: [String]
    var lockedFeatures: [String]
    
    init(
        isMember: Bool = true,
        tier: MembershipTier = .cat6,
        expiresAt: Date? = nil,
        isLifetime: Bool = true,
        totalWearHours: Double = 9999,
        unlockedFeatures: [String] = [],
        lockedFeatures: [String] = []
    ) {
        self.isMember = isMember
        self.tier = tier
        self.expiresAt = expiresAt
        self.isLifetime = isLifetime
        self.totalWearHours = totalWearHours
        self.unlockedFeatures = unlockedFeatures
        self.lockedFeatures = lockedFeatures
    }
    
    var tierProgress: Double {
        guard tier != .cat6 else { return 1.0 }
        let currentHours = totalWearHours
        let currentTierHours = tier.requiredHours
        let nextTierHours = MembershipTier(rawValue: tier.rawValue + 1)?.requiredHours ?? tier.requiredHours
        let progress = (currentHours - currentTierHours) / (nextTierHours - currentTierHours)
        return min(max(progress, 0), 1.0)
    }
    
    var hoursToNextTier: Double {
        guard tier != .cat6 else { return 0 }
        let nextTierHours = MembershipTier(rawValue: tier.rawValue + 1)?.requiredHours ?? tier.requiredHours
        return max(nextTierHours - totalWearHours, 0)
    }
    
    var expiresAtFormatted: String {
        guard let expiresAt = expiresAt else { return "永久有效" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter.string(from: expiresAt)
    }
}

// MARK: - 会员方案
struct MembershipPlan: Identifiable, Codable {
    let id: String
    let name: String
    let price: Double
    let currency: String
    let duration: PlanDuration
    let features: [String]
    let isBestValue: Bool
    
    enum PlanDuration: String, Codable {
        case monthly = "月度"
        case quarterly = "季度"
        case yearly = "年度"
        case lifetime = "永久"
        
        var displayName: String {
            switch self {
            case .monthly: return "月度会员"
            case .quarterly: return "季度会员"
            case .yearly: return "年度会员"
            case .lifetime: return "永久会员"
            }
        }
    }
    
    var priceFormatted: String {
        if price == 0 {
            return "免费"
        }
        return "¥\(String(format: "%.2f", price))"
    }
    
    var pricePerMonth: Double? {
        switch duration {
        case .monthly: return price
        case .quarterly: return price / 3
        case .yearly: return price / 12
        case .lifetime: return nil
        }
    }
}

extension MembershipPlan {
    static let availablePlans: [MembershipPlan] = [
        MembershipPlan(
            id: "com.podsstats.monthly",
            name: "月度会员",
            price: 12.00,
            currency: "CNY",
            duration: .monthly,
            features: ["解锁全部功能", "无限耳机数量", "高级统计图表", "年度回顾", "设备分享海报"],
            isBestValue: false
        ),
        MembershipPlan(
            id: "com.podsstats.quarterly",
            name: "季度会员",
            price: 30.00,
            currency: "CNY",
            duration: .quarterly,
            features: ["解锁全部功能", "无限耳机数量", "高级统计图表", "年度回顾", "设备分享海报"],
            isBestValue: false
        ),
        MembershipPlan(
            id: "com.podsstats.yearly",
            name: "年度会员",
            price: 98.00,
            currency: "CNY",
            duration: .yearly,
            features: ["解锁全部功能", "无限耳机数量", "高级统计图表", "年度回顾", "设备分享海报"],
            isBestValue: true
        ),
        MembershipPlan(
            id: "com.podsstats.lifetime",
            name: "永久会员",
            price: 198.00,
            currency: "CNY",
            duration: .lifetime,
            features: ["一次性购买，永久有效", "无限耳机数量", "高级统计图表", "年度回顾", "设备分享海报", "未来所有新功能"],
            isBestValue: false
        )
    ]
}
