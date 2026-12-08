import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var membershipService: MembershipService
    @EnvironmentObject var deviceService: DeviceService
    @State private var showingMembership = false
    
    var body: some View {
        NavigationView {
            List {
                // 会员卡片
                Section {
                    MembershipCard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                
                // 统计摘要
                Section(header: Text("统计摘要")) {
                    ProfileStatRow(icon: "headphones", title: "耳机数量", value: "\(deviceService.devices.count) 副", color: .blue)
                    ProfileStatRow(icon: "clock.fill", title: "总佩戴时长", value: "\(Int(deviceService.getTotalWearHours())) 小时", color: .orange)
                    ProfileStatRow(icon: "star.fill", title: "收藏耳机", value: "\(deviceService.getFavoriteDevices().count) 副", color: .yellow)
                }
                
                // 功能设置
                Section(header: Text("功能设置")) {
                    NavigationLink(destination: SettingsView()) {
                        Label("设置", systemImage: "gear")
                    }
                    
                    NavigationLink(destination: AppearanceSettingsView()) {
                        Label("外观", systemImage: "paintbrush")
                    }
                    
                    NavigationLink(destination: WidgetGuideView()) {
                        Label("小组件", systemImage: "rectangle.3.group")
                    }
                }
                
                // 数据管理
                Section(header: Text("数据管理")) {
                    NavigationLink(destination: iCloudSyncView()) {
                        Label("iCloud 同步", systemImage: "icloud")
                    }
                    
                    NavigationLink(destination: ExportDataView()) {
                        Label("导出数据", systemImage: "square.and.arrow.up")
                    }
                    
                    NavigationLink(destination: FAQView()) {
                        Label("常见问题", systemImage: "questionmark.circle")
                    }
                }
                
                // 关于
                Section(header: Text("关于")) {
                    HStack {
                        Label("版本", systemImage: "info.circle")
                        Spacer()
                        Text("1.1.0")
                            .foregroundColor(.secondary)
                    }
                    
                    NavigationLink(destination: PrivacyPolicyView()) {
                        Label("隐私政策", systemImage: "hand.raised")
                    }
                    
                    NavigationLink(destination: TermsOfServiceView()) {
                        Label("服务条款", systemImage: "doc.text")
                    }
                    
                    NavigationLink(destination: OpenSourceLicensesView()) {
                        Label("开源许可", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                }
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingMembership) {
                MembershipDetailView()
            }
        }
    }
}

// MARK: - 会员卡片
struct MembershipCard: View {
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "crown.fill")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: membershipService.currentTier.gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text(membershipService.currentTier.displayName)
                            .font(.title3.bold())
                    }
                    
                    if membershipService.isLifetime {
                        Text("永久会员")
                            .font(.caption)
                            .foregroundColor(.green)
                    } else if let expiresAt = membershipService.status.expiresAt {
                        Text("到期时间: \(membershipService.status.expiresAtFormatted)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // 进度条
                    if membershipService.currentTier != .cat6 {
                        VStack(alignment: .leading, spacing: 4) {
                            ProgressView(value: membershipService.status.tierProgress)
                                .progressViewStyle(.linear)
                                .tint(.orange)
                            
                            HStack {
                                Text("距离下一等级还需 \(Int(membershipService.status.hoursToNextTier)) 小时")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text("\(Int(membershipService.status.tierProgress * 100))%")
                                    .font(.caption2.bold())
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                
                Spacer()
                
                // 会员猫图
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: membershipService.currentTier.gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "cat.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color(.systemGray6), Color(.systemGray5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

// MARK: - 统计行
struct ProfileStatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - 会员详情视图
struct MembershipDetailView: View {
    @EnvironmentObject var membershipService: MembershipService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 会员等级
                    MembershipTierSection()
                    
                    // 会员权益
                    MembershipBenefitsSection()
                    
                    // 会员方案
                    MembershipPlansSection()
                }
                .padding()
            }
            .navigationTitle("会员详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct MembershipTierSection: View {
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(MembershipTier.allCases.filter { $0 != .none }) { tier in
                HStack {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: tier.gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "cat.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tier.displayName)
                            .font(.body.bold())
                        
                        Text("累计 \(Int(tier.requiredHours)) 小时")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if membershipService.currentTier.rawValue >= tier.rawValue {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
}

struct MembershipBenefitsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("会员权益")
                .font(.title3.bold())
            
            BenefitRow(icon: "infinity", text: "无限耳机数量")
            BenefitRow(icon: "chart.bar.fill", text: "高级统计图表")
            BenefitRow(icon: "calendar", text: "年度回顾")
            BenefitRow(icon: "square.and.arrow.up", text: "设备分享海报")
            BenefitRow(icon: "paintpalette", text: "自定义背景色")
            BenefitRow(icon: "sparkles", text: "粒子特效")
            BenefitRow(icon: "rectangle.3.group", text: "所有小组件")
            BenefitRow(icon: "yensign.circle.fill", text: "耳机价格查询")
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct BenefitRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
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

struct MembershipPlansSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("会员方案")
                .font(.title3.bold())
            
            ForEach(MembershipPlan.availablePlans) { plan in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(plan.name)
                                    .font(.body.bold())
                                
                                if plan.isBestValue {
                                    Text("最佳价值")
                                        .font(.caption2.bold())
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(Color.orange)
                                        .cornerRadius(8)
                                }
                            }
                            
                            if let pricePerMonth = plan.pricePerMonth {
                                Text("约 ¥\(String(format: "%.2f", pricePerMonth))/月")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Text(plan.priceFormatted)
                            .font(.title3.bold())
                            .foregroundColor(.orange)
                    }
                    
                    Text(plan.features.joined(separator: " · "))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - 占位视图
struct SettingsView: View {
    var body: some View {
        Text("设置")
            .navigationTitle("设置")
    }
}

struct AppearanceSettingsView: View {
    var body: some View {
        Text("外观设置")
            .navigationTitle("外观")
    }
}

struct WidgetGuideView: View {
    var body: some View {
        Text("小组件指南")
            .navigationTitle("小组件")
    }
}

struct iCloudSyncView: View {
    var body: some View {
        Text("iCloud 同步")
            .navigationTitle("iCloud 同步")
    }
}

struct ExportDataView: View {
    var body: some View {
        Text("导出数据")
            .navigationTitle("导出数据")
    }
}

struct FAQView: View {
    var body: some View {
        Text("常见问题")
            .navigationTitle("常见问题")
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        Text("隐私政策")
            .navigationTitle("隐私政策")
    }
}

struct TermsOfServiceView: View {
    var body: some View {
        Text("服务条款")
            .navigationTitle("服务条款")
    }
}

struct OpenSourceLicensesView: View {
    var body: some View {
        Text("开源许可")
            .navigationTitle("开源许可")
    }
}

#Preview {
    ProfileView()
        .environmentObject(MembershipService.shared)
        .environmentObject(DeviceService.shared)
}
