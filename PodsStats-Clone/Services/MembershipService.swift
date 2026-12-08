import Foundation
import SwiftUI
import Combine

// MARK: - 会员服务（破解版 - 全开）
class MembershipService: ObservableObject {
    static let shared = MembershipService()
    
    @Published var status: MembershipStatus
    @Published var isLoaded = false
    
    private init() {
        // 破解版：直接设置为最高会员等级
        self.status = MembershipStatus(
            isMember: true,
            tier: .cat6, // 传说猫会员
            expiresAt: nil,
            isLifetime: true,
            totalWearHours: 9999,
            unlockedFeatures: [
                "unlimited_devices",
                "advanced_statistics",
                "annual_recap",
                "device_share",
                "custom_background",
                "custom_app_icon",
                "price_lookup",
                "particle_effects",
                "all_widgets"
            ],
            lockedFeatures: []
        )
        self.isLoaded = true
    }
    
    // MARK: - 会员状态检查
    
    var isMember: Bool {
        return status.isMember
    }
    
    var currentTier: MembershipTier {
        return status.tier
    }
    
    var isLifetime: Bool {
        return status.isLifetime
    }
    
    // MARK: - 功能解锁检查
    
    func isFeatureUnlocked(_ feature: String) -> Bool {
        // 破解版：所有功能全部解锁
        return true
    }
    
    func canAddDevice(currentCount: Int) -> Bool {
        // 破解版：无限设备数量
        return true
    }
    
    func canUseAnnualRecap() -> Bool {
        return true
    }
    
    func canUseDeviceShare() -> Bool {
        return true
    }
    
    func canUseCustomBackground() -> Bool {
        return true
    }
    
    func canUsePriceLookup() -> Bool {
        return true
    }
    
    func canUseParticleEffects() -> Bool {
        return true
    }
    
    func canUseAllWidgets() -> Bool {
        return true
    }
    
    // MARK: - 会员方案
    
    func getAvailablePlans() -> [MembershipPlan] {
        return MembershipPlan.availablePlans
    }
    
    // MARK: - 模拟购买（破解版直接成功）
    
    func purchase(plan: MembershipPlan, completion: @escaping (Bool, String?) -> Void) {
        // 破解版：直接返回成功
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            completion(true, nil)
        }
    }
    
    func restorePurchases(completion: @escaping (Bool, String?) -> Void) {
        // 破解版：直接恢复
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            completion(true, nil)
        }
    }
    
    // MARK: - 更新佩戴时长（用于计算会员等级）
    
    func updateWearHours(_ hours: Double) {
        status.totalWearHours = hours
        
        // 根据时长自动升级
        if hours >= 1000 {
            status.tier = .cat6
        } else if hours >= 500 {
            status.tier = .cat5
        } else if hours >= 200 {
            status.tier = .cat4
        } else if hours >= 100 {
            status.tier = .cat3
        } else if hours >= 50 {
            status.tier = .cat2
        } else if hours >= 10 {
            status.tier = .cat1
        } else {
            status.tier = .none
        }
    }
}

// MARK: - 会员视图修饰器
struct MembershipRequiredModifier: ViewModifier {
    @EnvironmentObject var membershipService: MembershipService
    let feature: String
    @State private var showingPaywall = false
    
    func body(content: Content) -> some View {
        content
            .onTapGesture {
                if !membershipService.isFeatureUnlocked(feature) {
                    showingPaywall = true
                }
            }
            .sheet(isPresented: $showingPaywall) {
                MembershipPaywallView()
            }
    }
}

extension View {
    func membershipRequired(_ feature: String) -> some View {
        modifier(MembershipRequiredModifier(feature: feature))
    }
}

// MARK: - 会员付费墙视图（占位）
struct MembershipPaywallView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        NavigationView {
            VStack {
                // 会员猫图
                Image(systemName: "crown.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .padding(.top, 40)
                
                Text("解锁 PodsStats 会员")
                    .font(.title.bold())
                    .padding(.top, 20)
                
                Text("享受所有高级功能")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // 功能列表
                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow(icon: "infinity", text: "无限耳机数量")
                    FeatureRow(icon: "chart.bar.fill", text: "高级统计图表")
                    FeatureRow(icon: "calendar", text: "年度回顾")
                    FeatureRow(icon: "square.and.arrow.up", text: "设备分享海报")
                    FeatureRow(icon: "paintpalette", text: "自定义背景色")
                    FeatureRow(icon: "sparkles", text: "粒子特效")
                }
                .padding()
                
                Spacer()
                
                // 购买按钮（破解版直接关闭）
                Button(action: {
                    dismiss()
                }) {
                    Text("已拥有会员")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.orange)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
    }
}
