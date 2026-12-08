import Foundation

// MARK: - 统计数据模型
struct StatisticsData {
    let todayWearMinutes: Int
    let weekWearMinutes: Int
    let monthWearMinutes: Int
    let yearWearHours: Double
    let totalWearHours: Double
    let averageDailyMinutes: Int
    let longestSession: WearSession
    let hourlyDistribution: [HourlyData]
    let weeklyDistribution: [WeeklyData]
    let monthlyTrend: [MonthlyData]
    let volumeDistribution: VolumeData?
    
    init(
        todayWearMinutes: Int = 0,
        weekWearMinutes: Int = 0,
        monthWearMinutes: Int = 0,
        yearWearHours: Double = 0,
        totalWearHours: Double = 0,
        averageDailyMinutes: Int = 0,
        longestSession: WearSession = WearSession(),
        hourlyDistribution: [HourlyData] = [],
        weeklyDistribution: [WeeklyData] = [],
        monthlyTrend: [MonthlyData] = [],
        volumeDistribution: VolumeData? = nil
    ) {
        self.todayWearMinutes = todayWearMinutes
        self.weekWearMinutes = weekWearMinutes
        self.monthWearMinutes = monthWearMinutes
        self.yearWearHours = yearWearHours
        self.totalWearHours = totalWearHours
        self.averageDailyMinutes = averageDailyMinutes
        self.longestSession = longestSession
        self.hourlyDistribution = hourlyDistribution
        self.weeklyDistribution = weeklyDistribution
        self.monthlyTrend = monthlyTrend
        self.volumeDistribution = volumeDistribution
    }
}

// MARK: - 佩戴记录
struct WearSession: Identifiable, Codable {
    let id: UUID
    let deviceName: String
    let startDate: Date
    let endDate: Date
    let durationMinutes: Int
    let mood: Mood?
    
    init(
        id: UUID = UUID(),
        deviceName: String = "",
        startDate: Date = Date(),
        endDate: Date = Date(),
        durationMinutes: Int = 0,
        mood: Mood? = nil
    ) {
        self.id = id
        self.deviceName = deviceName
        self.startDate = startDate
        self.endDate = endDate
        self.durationMinutes = durationMinutes
        self.mood = mood
    }
    
    var durationFormatted: String {
        if durationMinutes >= 60 {
            let hours = durationMinutes / 60
            let mins = durationMinutes % 60
            return "\(hours)小时\(mins)分钟"
        }
        return "\(durationMinutes)分钟"
    }
}

// MARK: - 24小时分布数据
struct HourlyData: Identifiable {
    let id = UUID()
    let hour: Int // 0-23
    let minutes: Int
    
    var hourFormatted: String {
        String(format: "%02d:00", hour)
    }
}

// MARK: - 7日分布数据
struct WeeklyData: Identifiable {
    let id = UUID()
    let date: Date
    let minutes: Int
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }
}

// MARK: - 月度趋势数据
struct MonthlyData: Identifiable {
    let id = UUID()
    let month: Date
    let hours: Double
    
    var monthName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: month)
    }
    
    var shortMonthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月"
        return formatter.string(from: month)
    }
}

// MARK: - 音量分布数据
struct VolumeData {
    let measuredHours: Double
    let belowThreshold: Double
    let aboveThreshold: Double
    let peakVolume: Double
    let distribution: [VolumeBucket]
    
    struct VolumeBucket: Identifiable {
        let id = UUID()
        let range: String // e.g., "60-65 dB(A)"
        let hours: Double
        let percentage: Double
    }
}

// MARK: - 年度回顾数据
struct AnnualRecapData {
    let year: Int
    let totalHours: Double
    let recordedDays: Int
    let favoriteDevice: HeadphoneDevice?
    let favoriteMonth: Date?
    let peakDay: Date?
    let peakDayHours: Double
    let longestSession: WearSession?
    let milestone: RecapMilestone
    let volumeData: VolumeData?
    
    enum RecapMilestone: String, Codable {
        case normal = "人之常情"
        case enough = "听得够久"
        case daily = "耳机天天戴！"
        case worthIt = "耳机戴回本了！"
        case welded = "耳机焊耳朵上了！"
        case bodyPart = "耳机成人体部件了！"
        case unimaginable = "想不到了！！！"
        
        var description: String {
            rawValue
        }
    }
    
    var totalHoursFormatted: String {
        "约 \(Int(totalHours)) 小时"
    }
    
    var favoriteMonthFormatted: String {
        guard let month = favoriteMonth else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月"
        return "\(formatter.string(from: month))戴得最久"
    }
}

// MARK: - 设备排名数据
struct DeviceRanking: Identifiable {
    let id = UUID()
    let device: HeadphoneDevice
    let rank: Int
    let wearHours: Double
    let percentage: Double
    
    var wearHoursFormatted: String {
        let hours = Int(wearHours)
        let minutes = Int((wearHours - Double(hours)) * 60)
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
}
