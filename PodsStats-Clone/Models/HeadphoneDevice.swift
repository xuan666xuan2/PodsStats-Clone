import Foundation
import SwiftUI

// MARK: - 耳机设备模型
struct HeadphoneDevice: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var brand: String
    var model: String
    var productId: String? // 对应 HeadphoneArtworkCatalog 中的产品 ID
    var imageURL: String?
    
    // 使用统计
    var totalWearHours: Double
    var todayWearMinutes: Int
    var lastUsedDate: Date
    
    // 电量信息（AirPods 等支持的设备）
    var batteryLevel: Int? // 0-100
    var caseBatteryLevel: Int?
    var leftBatteryLevel: Int?
    var rightBatteryLevel: Int?
    
    // 自定义设置
    var cardColorHex: String
    var backgroundImageName: String?
    var isFavorite: Bool
    var purchaseDate: Date?
    var price: Double?
    
    // 心情记录
    var moodHistory: [MoodEntry]
    
    init(
        id: UUID = UUID(),
        name: String,
        brand: String,
        model: String,
        productId: String? = nil,
        imageURL: String? = nil,
        totalWearHours: Double = 0,
        todayWearMinutes: Int = 0,
        lastUsedDate: Date = Date(),
        batteryLevel: Int? = nil,
        caseBatteryLevel: Int? = nil,
        leftBatteryLevel: Int? = nil,
        rightBatteryLevel: Int? = nil,
        cardColorHex: String = "#FFFFFF",
        backgroundImageName: String? = nil,
        isFavorite: Bool = false,
        purchaseDate: Date? = nil,
        price: Double? = nil,
        moodHistory: [MoodEntry] = []
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.model = model
        self.productId = productId
        self.imageURL = imageURL
        self.totalWearHours = totalWearHours
        self.todayWearMinutes = todayWearMinutes
        self.lastUsedDate = lastUsedDate
        self.batteryLevel = batteryLevel
        self.caseBatteryLevel = caseBatteryLevel
        self.leftBatteryLevel = leftBatteryLevel
        self.rightBatteryLevel = rightBatteryLevel
        self.cardColorHex = cardColorHex
        self.backgroundImageName = backgroundImageName
        self.isFavorite = isFavorite
        self.purchaseDate = purchaseDate
        self.price = price
        self.moodHistory = moodHistory
    }
    
    // 计算属性
    var totalWearHoursFormatted: String {
        let hours = Int(totalWearHours)
        let minutes = Int((totalWearHours - Double(hours)) * 60)
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
    
    var todayWearFormatted: String {
        if todayWearMinutes >= 60 {
            let hours = todayWearMinutes / 60
            let mins = todayWearMinutes % 60
            return "\(hours)小时\(mins)分钟"
        }
        return "\(todayWearMinutes)分钟"
    }
    
    var displayName: String {
        if name.isEmpty {
            return "\(brand) \(model)"
        }
        return name
    }
    
    var cardColor: Color {
        Color(hex: cardColorHex) ?? .white
    }
}

// MARK: - 心情记录
struct MoodEntry: Identifiable, Codable, Hashable {
    let id: UUID
    var date: Date
    var mood: Mood
    var wearMinutes: Int
    
    init(id: UUID = UUID(), date: Date = Date(), mood: Mood, wearMinutes: Int) {
        self.id = id
        self.date = date
        self.mood = mood
        self.wearMinutes = wearMinutes
    }
}

enum Mood: String, Codable, CaseIterable {
    case happy = "开心"
    case relaxed = "放松"
    case focused = "专注"
    case energetic = "活力"
    case calm = "平静"
    case sad = "低落"
    case tired = "疲惫"
    
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .relaxed: return "😌"
        case .focused: return "🎯"
        case .energetic: return "⚡"
        case .calm: return "☮️"
        case .sad: return "😢"
        case .tired: return "😴"
        }
    }
}

// MARK: - 颜色扩展
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}
