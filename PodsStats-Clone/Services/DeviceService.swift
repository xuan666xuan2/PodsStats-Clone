import Foundation
import SwiftUI
import Combine

// MARK: - 设备管理服务
class DeviceService: ObservableObject {
    static let shared = DeviceService()
    
    @Published var devices: [HeadphoneDevice] = []
    @Published var isLoading = false
    
    private let devicesKey = "saved_devices"
    
    private init() {
        loadDevices()
        if devices.isEmpty {
            loadSampleData()
        }
    }
    
    // MARK: - 数据持久化
    
    func saveDevices() {
        if let data = try? JSONEncoder().encode(devices) {
            UserDefaults.standard.set(data, forKey: devicesKey)
        }
    }
    
    func loadDevices() {
        if let data = UserDefaults.standard.data(forKey: devicesKey),
           let decoded = try? JSONDecoder().decode([HeadphoneDevice].self, from: data) {
            devices = decoded
        }
    }
    
    // MARK: - 示例数据
    
    func loadSampleData() {
        devices = [
            HeadphoneDevice(
                name: "AirPods Pro 2",
                brand: "Apple",
                model: "AirPods Pro 2 (USB-C)",
                productId: "apple-airpods-pro-2-usbc",
                totalWearHours: 256.5,
                todayWearMinutes: 180,
                lastUsedDate: Date(),
                batteryLevel: 85,
                caseBatteryLevel: 92,
                leftBatteryLevel: 85,
                rightBatteryLevel: 83,
                cardColorHex: "#FFFFFF",
                isFavorite: true,
                purchaseDate: Calendar.current.date(byAdding: .month, value: -6, to: Date()),
                price: 1899
            ),
            HeadphoneDevice(
                name: "Sony WH-1000XM5",
                brand: "Sony",
                model: "WH-1000XM5",
                productId: "sony-wh-1000xm5",
                totalWearHours: 128.3,
                todayWearMinutes: 45,
                lastUsedDate: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
                batteryLevel: 60,
                cardColorHex: "#1A1A1A",
                isFavorite: false,
                purchaseDate: Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date(),
                price: 2999
            ),
            HeadphoneDevice(
                name: "Bose QC Ultra",
                brand: "Bose",
                model: "QuietComfort Ultra Earbuds",
                productId: "bose-qc-ultra-earbuds",
                totalWearHours: 89.7,
                todayWearMinutes: 120,
                lastUsedDate: Date(),
                batteryLevel: 70,
                caseBatteryLevel: 80,
                leftBatteryLevel: 70,
                rightBatteryLevel: 68,
                cardColorHex: "#003366",
                isFavorite: true,
                purchaseDate: Calendar.current.date(byAdding: .month, value: -2, to: Date()),
                price: 2299
            ),
            HeadphoneDevice(
                name: "AirPods Max",
                brand: "Apple",
                model: "AirPods Max",
                productId: "apple-airpods-max-1",
                totalWearHours: 45.2,
                todayWearMinutes: 0,
                lastUsedDate: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date(),
                batteryLevel: 30,
                cardColorHex: "#E5E5EA",
                isFavorite: false,
                purchaseDate: Calendar.current.date(byAdding: .year, value: -1, to: Date()) ?? Date(),
                price: 4399
            )
        ]
        saveDevices()
    }
    
    // MARK: - 设备操作
    
    func addDevice(_ device: HeadphoneDevice) {
        devices.append(device)
        saveDevices()
    }
    
    func updateDevice(_ device: HeadphoneDevice) {
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index] = device
            saveDevices()
        }
    }
    
    func deleteDevice(_ device: HeadphoneDevice) {
        devices.removeAll { $0.id == device.id }
        saveDevices()
    }
    
    func deleteDevices(at offsets: IndexSet) {
        devices.remove(atOffsets: offsets)
        saveDevices()
    }
    
    func toggleFavorite(_ device: HeadphoneDevice) {
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index].isFavorite.toggle()
            saveDevices()
        }
    }
    
    // MARK: - 统计计算
    
    func getTotalWearHours() -> Double {
        return devices.reduce(0) { $0 + $1.totalWearHours }
    }
    
    func getTodayWearMinutes() -> Int {
        return devices.reduce(0) { $0 + $1.todayWearMinutes }
    }
    
    func getTodayWearHoursFormatted() -> String {
        let minutes = getTodayWearMinutes()
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)小时\(mins)分钟"
        }
        return "\(minutes)分钟"
    }
    
    func getFavoriteDevice() -> HeadphoneDevice? {
        return devices.max(by: { $0.totalWearHours < $1.totalWearHours })
    }
    
    func getDeviceRanking() -> [DeviceRanking] {
        let totalHours = getTotalWearHours()
        let sorted = devices.sorted { $0.totalWearHours > $1.totalWearHours }
        return sorted.enumerated().map { index, device in
            DeviceRanking(
                device: device,
                rank: index + 1,
                wearHours: device.totalWearHours,
                percentage: totalHours > 0 ? (device.totalWearHours / totalHours) * 100 : 0
            )
        }
    }
    
    // MARK: - 24小时分布（模拟数据）
    
    func getHourlyDistribution() -> [HourlyData] {
        // 模拟24小时分布数据
        let pattern = [5, 3, 2, 1, 1, 2, 15, 45, 60, 55, 50, 48, 52, 58, 55, 50, 45, 65, 80, 75, 60, 40, 20, 10]
        return (0..<24).map { hour in
            HourlyData(hour: hour, minutes: pattern[hour])
        }
    }
    
    // MARK: - 7日分布（模拟数据）
    
    func getWeeklyDistribution() -> [WeeklyData] {
        let calendar = Calendar.current
        let today = Date()
        let minutes = [180, 220, 150, 200, 180, 240, 160]
        
        return (0..<7).reversed().map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
            return WeeklyData(date: date, minutes: minutes[6 - daysAgo])
        }
    }
    
    // MARK: - 月度趋势（模拟数据）
    
    func getMonthlyTrend() -> [MonthlyData] {
        let calendar = Calendar.current
        let today = Date()
        let hours = [45.5, 52.3, 48.7, 61.2, 55.8, 58.4, 63.1, 59.7, 67.3, 62.5, 58.9, 65.4]
        
        return (0..<12).reversed().map { monthsAgo in
            let date = calendar.date(byAdding: .month, value: -monthsAgo, to: today)!
            return MonthlyData(month: date, hours: hours[11 - monthsAgo])
        }
    }
    
    // MARK: - 搜索设备
    
    func searchDevices(query: String) -> [HeadphoneDevice] {
        guard !query.isEmpty else { return devices }
        let lowerQuery = query.lowercased()
        return devices.filter { device in
            device.name.lowercased().contains(lowerQuery) ||
            device.brand.lowercased().contains(lowerQuery) ||
            device.model.lowercased().contains(lowerQuery)
        }
    }
    
    // MARK: - 按品牌分组
    
    func getDevicesGroupedByBrand() -> [String: [HeadphoneDevice]] {
        return Dictionary(grouping: devices, by: { $0.brand })
    }
    
    // MARK: - 按收藏筛选
    
    func getFavoriteDevices() -> [HeadphoneDevice] {
        return devices.filter { $0.isFavorite }
    }
}
