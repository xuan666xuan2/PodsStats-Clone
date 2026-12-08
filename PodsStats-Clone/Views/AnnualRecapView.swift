import SwiftUI

struct AnnualRecapView: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var membershipService: MembershipService
    @State private var currentPage = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 年度回顾入口
                    RecapEntryCard()
                    
                    // 回顾页面
                    RecapPages()
                }
                .padding()
            }
            .navigationTitle("年度回顾")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - 年度回顾入口卡片
struct RecapEntryCard: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var membershipService: MembershipService
    
    var body: some View {
        VStack(spacing: 16) {
            // 年份标题
            Text("2026")
                .font(.system(size: 60, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange, .pink, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("年度回顾")
                .font(.title2.bold())
            
            Text("你和耳机的\n这一年")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // 总时长
            VStack(spacing: 4) {
                Text("约 \(Int(deviceService.getTotalWearHours())) 小时")
                    .font(.title.bold())
                    .foregroundColor(.orange)
                
                Text("总佩戴时长")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray5))
            .cornerRadius(12)
            
            // 开始按钮
            Button(action: {}) {
                HStack {
                    Text("查看我的年度回顾")
                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.orange, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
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

// MARK: - 回顾页面
struct RecapPages: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(spacing: 16) {
            // 最常戴的耳机
            FavoriteDeviceCard()
            
            // 戴得最久的月份
            FavoriteMonthCard()
            
            // 戴得最久的一天
            PeakDayCard()
            
            // 单次最长佩戴
            LongestSessionCard()
            
            // 里程碑
            MilestoneCard()
            
            // 年度总结
            YearSummaryCard()
        }
    }
}

struct FavoriteDeviceCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        if let favorite = deviceService.getFavoriteDevice() {
            VStack(spacing: 12) {
                Text("最常陪你的耳机")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                ZStack {
                    Circle()
                        .fill(favorite.cardColor.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "airpodspro")
                        .font(.system(size: 40))
                        .foregroundColor(favorite.cardColor)
                }
                
                Text(favorite.displayName)
                    .font(.title3.bold())
                
                Text(favorite.totalWearHoursFormatted)
                    .font(.subheadline)
                    .foregroundColor(.orange)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
    }
}

struct FavoriteMonthCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        let monthlyData = deviceService.getMonthlyTrend()
        if let maxMonth = monthlyData.max(by: { $0.hours < $1.hours }) {
            VStack(spacing: 12) {
                Text("戴得最久的月份")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Image(systemName: "calendar")
                    .font(.system(size: 40))
                    .foregroundColor(.blue)
                
                Text(maxMonth.monthName)
                    .font(.title3.bold())
                
                Text("\(Int(maxMonth.hours)) 小时")
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
    }
}

struct PeakDayCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("戴得最久的一天")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Image(systemName: "sun.max.fill")
                .font(.system(size: 40))
                .foregroundColor(.yellow)
            
            Text("12月24日")
                .font(.title3.bold())
            
            Text("8 小时 32 分钟")
                .font(.subheadline)
                .foregroundColor(.yellow)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct LongestSessionCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("单次最长佩戴")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Image(systemName: "timer")
                .font(.system(size: 40))
                .foregroundColor(.green)
            
            Text("5 小时 18 分钟")
                .font(.title3.bold())
            
            Text("11月15日")
                .font(.subheadline)
                .foregroundColor(.green)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct MilestoneCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var milestone: String {
        let hours = deviceService.getTotalWearHours()
        if hours >= 1000 {
            return "耳机成人体部件了！"
        } else if hours >= 500 {
            return "耳机焊耳朵上了！"
        } else if hours >= 200 {
            return "耳机戴回本了！"
        } else if hours >= 100 {
            return "耳机天天戴！"
        } else if hours >= 50 {
            return "听得够久"
        } else {
            return "人之常情"
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text("你的里程碑")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Image(systemName: "trophy.fill")
                .font(.system(size: 40))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(milestone)
                .font(.title3.bold())
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

struct YearSummaryCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(spacing: 16) {
            Text("这一年")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("和耳机一起度过")
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            
            HStack(spacing: 30) {
                VStack(spacing: 4) {
                    Text("\(deviceService.devices.count)")
                        .font(.title.bold())
                        .foregroundColor(.orange)
                    Text("副耳机")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 4) {
                    Text("\(Int(deviceService.getTotalWearHours()))")
                        .font(.title.bold())
                        .foregroundColor(.blue)
                    Text("小时")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 4) {
                    Text("365")
                        .font(.title.bold())
                        .foregroundColor(.green)
                    Text("天")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            Text("感谢您选择 PodsStats")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("祝您2027年身体健康，万事如意！")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

#Preview {
    AnnualRecapView()
        .environmentObject(DeviceService.shared)
        .environmentObject(MembershipService.shared)
}
