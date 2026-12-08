import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 总览卡片
                    StatsOverviewCard()
                    
                    // 24小时分布
                    HourlyDistributionChart()
                    
                    // 7日趋势
                    WeeklyTrendChart()
                    
                    // 月度趋势
                    MonthlyTrendChart()
                    
                    // 设备排名
                    DeviceRankingList()
                }
                .padding()
            }
            .navigationTitle("统计")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - 统计总览卡片
struct StatsOverviewCard: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                StatItem(
                    title: "今日",
                    value: "\(deviceService.getTodayWearMinutes())",
                    unit: "分钟",
                    icon: "sun.max.fill",
                    color: .orange
                )
                
                Divider()
                    .frame(height: 50)
                
                StatItem(
                    title: "本周",
                    value: "\(deviceService.getWeeklyDistribution().reduce(0) { $0 + $1.minutes } / 60)",
                    unit: "小时",
                    icon: "calendar",
                    color: .blue
                )
                
                Divider()
                    .frame(height: 50)
                
                StatItem(
                    title: "总计",
                    value: "\(Int(deviceService.getTotalWearHours()))",
                    unit: "小时",
                    icon: "chart.bar.fill",
                    color: .green
                )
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

struct StatItem: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            HStack(alignment: .bottom, spacing: 2) {
                Text(value)
                    .font(.title.bold())
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 24小时分布图表
struct HourlyDistributionChart: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("24小时分布")
                    .font(.title3.bold())
                
                Spacer()
                
                Image(systemName: "clock")
                    .foregroundColor(.secondary)
            }
            
            // 柱状图
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(deviceService.getHourlyDistribution()) { data in
                    VStack(spacing: 4) {
                        Spacer()
                        
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        data.minutes > 50 ? .red : .orange,
                                        data.minutes > 50 ? .orange : .yellow
                                    ],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: CGFloat(data.minutes) * 1.2)
                            .cornerRadius(2)
                        
                        if data.hour % 6 == 0 {
                            Text("\(data.hour)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .frame(height: 120)
            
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

// MARK: - 7日趋势图表
struct WeeklyTrendChart: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("7日趋势")
                    .font(.title3.bold())
                
                Spacer()
                
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.secondary)
            }
            
            // 柱状图
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(deviceService.getWeeklyDistribution()) { data in
                    VStack(spacing: 8) {
                        Text("\(data.minutes / 60)h")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 30, height: CGFloat(data.minutes) * 0.4)
                            .cornerRadius(4)
                        
                        Text(data.dayName)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(height: 150)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - 月度趋势图表
struct MonthlyTrendChart: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("月度趋势")
                    .font(.title3.bold())
                
                Spacer()
                
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.secondary)
            }
            
            // 折线图（简化版）
            GeometryReader { geometry in
                let data = deviceService.getMonthlyTrend()
                let maxHours = data.map { $0.hours }.max() ?? 1
                let stepX = geometry.size.width / CGFloat(data.count - 1)
                
                ZStack {
                    // 背景网格
                    ForEach(0..<4) { i in
                        Path { path in
                            let y = geometry.size.height * CGFloat(i) / 3
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                        }
                        .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [4]))
                    }
                    
                    // 折线
                    Path { path in
                        for (index, item) in data.enumerated() {
                            let x = CGFloat(index) * stepX
                            let y = geometry.size.height - (CGFloat(item.hours / maxHours) * geometry.size.height * 0.8)
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                    )
                    
                    // 数据点
                    ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                        let x = CGFloat(index) * stepX
                        let y = geometry.size.height - (CGFloat(item.hours / maxHours) * geometry.size.height * 0.8)
                        
                        Circle()
                            .fill(Color.purple)
                            .frame(width: 8, height: 8)
                            .position(x: x, y: y)
                    }
                }
            }
            .frame(height: 150)
            
            // X轴标签
            HStack {
                ForEach(deviceService.getMonthlyTrend().filter { _ in Bool.random() || true }.prefix(6)) { data in
                    Text(data.shortMonthName)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - 设备排名列表
struct DeviceRankingList: View {
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("设备排名")
                    .font(.title3.bold())
                
                Spacer()
                
                Image(systemName: "trophy.fill")
                    .foregroundColor(.yellow)
            }
            
            ForEach(deviceService.getDeviceRanking()) { ranking in
                DeviceRankingRow(ranking: ranking)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct DeviceRankingRow: View {
    let ranking: DeviceRanking
    
    var body: some View {
        HStack(spacing: 12) {
            // 排名
            Text("\(ranking.rank)")
                .font(.title3.bold())
                .foregroundColor(ranking.rank <= 3 ? .yellow : .secondary)
                .frame(width: 30)
            
            // 设备图标
            ZStack {
                Circle()
                    .fill(ranking.device.cardColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "airpodspro")
                    .font(.body)
                    .foregroundColor(ranking.device.cardColor)
            }
            
            // 设备信息
            VStack(alignment: .leading, spacing: 2) {
                Text(ranking.device.displayName)
                    .font(.body.bold())
                
                HStack(spacing: 8) {
                    Text(ranking.wearHoursFormatted)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("·")
                        .foregroundColor(.secondary)
                    
                    Text("\(ranking.percentage, specifier: "%.1f")%")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            // 进度条
            ProgressView(value: ranking.percentage / 100.0)
                .frame(width: 60)
                .tint(.orange)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    StatisticsView()
        .environmentObject(DeviceService.shared)
}
