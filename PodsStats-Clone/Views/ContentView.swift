import SwiftUI

struct ContentView: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var membershipService: MembershipService
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 首页 - 今日统计
            TodayView()
                .tabItem {
                    Label("今日", systemImage: "sun.max.fill")
                }
                .tag(0)
            
            // 设备列表
            DeviceListView()
                .tabItem {
                    Label("耳机", systemImage: "headphones")
                }
                .tag(1)
            
            // 统计图表
            StatisticsView()
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .tag(2)
            
            // 年度回顾
            AnnualRecapView()
                .tabItem {
                    Label("回顾", systemImage: "calendar")
                }
                .tag(3)
            
            // 个人中心
            ProfileView()
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(.orange)
    }
}

// MARK: - 今日视图
struct TodayView: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 今日佩戴时长卡片
                    TodayHeroCard()
                    
                    // 设备概览
                    DeviceOverviewSection()
                    
                    // 24小时分布
                    HourlyDistributionCard()
                    
                    // 7日趋势
                    WeeklyTrendCard()
                }
                .padding()
            }
            .navigationTitle("PodsStats")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "bell")
                    }
                }
            }
        }
    }
}

// MARK: - 今日英雄卡片
struct TodayHeroCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日佩戴")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(deviceService.getTodayWearHoursFormatted())
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                // 会员等级图标
                MembershipTierBadge()
            }
            
            // 进度条
            ProgressView(value: min(Double(deviceService.getTodayWearMinutes()) / 480.0, 1.0))
                .progressViewStyle(.linear)
                .tint(.orange)
            
            HStack {
                Text("目标: 8小时")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(deviceService.getTodayWearMinutes() / 480 * 100, specifier: "%.0f")%")
                    .font(.caption.bold())
                    .foregroundColor(.orange)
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
        .cornerRadius(20)
    }
}

// MARK: - 会员等级徽章
struct MembershipTierBadge: View {
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "crown.fill")
                .font(.title)
                .foregroundStyle(
                    LinearGradient(
                        colors: membershipService.currentTier.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(membershipService.currentTier.displayName)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - 设备概览区域
struct DeviceOverviewSection: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("我的耳机")
                    .font(.title3.bold())
                
                Spacer()
                
                NavigationLink(destination: DeviceListView()) {
                    Text("查看全部")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(deviceService.devices.prefix(5)) { device in
                        DeviceCard(device: device)
                    }
                }
            }
        }
    }
}

// MARK: - 设备卡片
struct DeviceCard: View {
    let device: HeadphoneDevice
    
    var body: some View {
        VStack(spacing: 12) {
            // 耳机图标
            ZStack {
                Circle()
                    .fill(device.cardColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "airpodspro")
                    .font(.title)
                    .foregroundColor(device.cardColor)
            }
            
            // 设备名称
            Text(device.displayName)
                .font(.caption.bold())
                .lineLimit(1)
                .frame(width: 100)
            
            // 电量
            if let battery = device.batteryLevel {
                HStack(spacing: 4) {
                    Image(systemName: battery > 20 ? "battery.75" : "battery.25")
                        .font(.caption2)
                    Text("\(battery)%")
                        .font(.caption2)
                }
                .foregroundColor(battery > 20 ? .green : .red)
            }
            
            // 今日佩戴
            Text(device.todayWearFormatted)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 140, height: 160)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - 24小时分布卡片
struct HourlyDistributionCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("24小时分布")
                .font(.title3.bold())
            
            // 简化的柱状图
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(deviceService.getHourlyDistribution()) { data in
                    VStack(spacing: 4) {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.orange, .yellow],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 8, height: CGFloat(data.minutes) * 0.8)
                            .cornerRadius(2)
                    }
                }
            }
            .frame(height: 100)
            
            HStack {
                Text("0时")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("12时")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("24时")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - 7日趋势卡片
struct WeeklyTrendCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("7日趋势")
                .font(.title3.bold())
            
            // 简化的折线图
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(deviceService.getWeeklyDistribution()) { data in
                    VStack(spacing: 4) {
                        Rectangle()
                            .fill(Color.blue.opacity(0.6))
                            .frame(width: 30, height: CGFloat(data.minutes) * 0.3)
                            .cornerRadius(4)
                        
                        Text(data.dayName)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

#Preview {
    ContentView()
        .environmentObject(DeviceService.shared)
        .environmentObject(MembershipService.shared)
        .environmentObject(ProductService.shared)
}
