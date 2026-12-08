import SwiftUI

struct DeviceListView: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var productService: ProductService
    @State private var showingAddDevice = false
    @State private var searchText = ""
    @State private var selectedDevice: HeadphoneDevice?
    
    var filteredDevices: [HeadphoneDevice] {
        if searchText.isEmpty {
            return deviceService.devices
        }
        return deviceService.searchDevices(query: searchText)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 搜索栏
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("搜索耳机", text: $searchText)
                        .textFieldStyle(.plain)
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding()
                
                // 设备列表
                List {
                    ForEach(filteredDevices) { device in
                        DeviceListRow(device: device)
                            .onTapGesture {
                                selectedDevice = device
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deviceService.deleteDevice(device)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                                
                                Button {
                                    deviceService.toggleFavorite(device)
                                } label: {
                                    Label(
                                        device.isFavorite ? "取消收藏" : "收藏",
                                        systemImage: device.isFavorite ? "star.slash" : "star.fill"
                                    )
                                }
                                .tint(.yellow)
                            }
                    }
                    .onDelete(perform: deviceService.deleteDevices)
                }
                .listStyle(.plain)
            }
            .navigationTitle("我的耳机")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddDevice = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddDevice) {
                AddDeviceView()
            }
            .sheet(item: $selectedDevice) { device in
                DeviceDetailView(device: device)
            }
        }
    }
}

// MARK: - 设备列表行
struct DeviceListRow: View {
    let device: HeadphoneDevice
    
    var body: some View {
        HStack(spacing: 16) {
            // 耳机图标
            ZStack {
                Circle()
                    .fill(device.cardColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "airpodspro")
                    .font(.title2)
                    .foregroundColor(device.cardColor)
            }
            
            // 设备信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(device.displayName)
                        .font(.body.bold())
                    
                    if device.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                
                Text(device.brand)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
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
                    
                    // 总时长
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption2)
                        Text(device.totalWearHoursFormatted)
                            .font(.caption2)
                    }
                    .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - 添加设备视图
struct AddDeviceView: View {
    @EnvironmentObject var deviceService: DeviceService
    @EnvironmentObject var productService: ProductService
    @Environment(\.dismiss) var dismiss
    @State private var showingSearch = false
    @State private var selectedProduct: HeadphoneProduct?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 从目录选择
                Button(action: { showingSearch = true }) {
                    VStack(spacing: 12) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        
                        Text("从耳机目录选择")
                            .font(.headline)
                        
                        Text("从 \(productService.products.count) 款耳机中选择")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                }
                
                // 手动添加
                Button(action: {
                    // 手动添加逻辑
                }) {
                    VStack(spacing: 12) {
                        Image(systemName: "keyboard")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        
                        Text("手动添加")
                            .font(.headline)
                        
                        Text("输入耳机品牌和型号")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("添加耳机")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingSearch) {
                HeadphoneSearchView { product in
                    selectedProduct = product
                    let device = productService.createDevice(from: product)
                    deviceService.addDevice(device)
                    dismiss()
                }
                .environmentObject(productService)
            }
        }
    }
}

// MARK: - 设备详情视图
struct DeviceDetailView: View {
    let device: HeadphoneDevice
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 设备头部
                    DeviceDetailHeader(device: device)
                    
                    // 统计卡片
                    DeviceStatsCards(device: device)
                    
                    // 操作按钮
                    DeviceActionButtons(device: device)
                }
                .padding()
            }
            .navigationTitle(device.displayName)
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

struct DeviceDetailHeader: View {
    let device: HeadphoneDevice
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(device.cardColor.opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "airpodspro")
                    .font(.system(size: 50))
                    .foregroundColor(device.cardColor)
            }
            
            Text(device.displayName)
                .font(.title2.bold())
            
            Text(device.brand)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // 电量显示
            if let battery = device.batteryLevel {
                HStack(spacing: 20) {
                    BatteryIndicator(level: battery, label: "总电量")
                    if let left = device.leftBatteryLevel {
                        BatteryIndicator(level: left, label: "左耳")
                    }
                    if let right = device.rightBatteryLevel {
                        BatteryIndicator(level: right, label: "右耳")
                    }
                    if let caseBattery = device.caseBatteryLevel {
                        BatteryIndicator(level: caseBattery, label: "充电盒")
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(20)
    }
}

struct BatteryIndicator: View {
    let level: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                    .frame(width: 40, height: 40)
                
                Circle()
                    .trim(from: 0, to: CGFloat(level) / 100.0)
                    .stroke(level > 20 ? Color.green : Color.red, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))
                
                Text("\(level)%")
                    .font(.caption2.bold())
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

struct DeviceStatsCards: View {
    let device: HeadphoneDevice
    
    var body: some View {
        VStack(spacing: 12) {
            StatCard(title: "总佩戴时长", value: device.totalWearHoursFormatted, icon: "clock.fill", color: .orange)
            StatCard(title: "今日佩戴", value: device.todayWearFormatted, icon: "sun.max.fill", color: .yellow)
            StatCard(title: "购买日期", value: device.purchaseDate.map { formatDate($0) } ?? "未记录", icon: "calendar", color: .blue)
            if let price = device.price {
                StatCard(title: "购买价格", value: "¥\(Int(price))", icon: "yensign.circle.fill", color: .green)
            }
        }
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body.bold())
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct DeviceActionButtons: View {
    let device: HeadphoneDevice
    @EnvironmentObject var deviceService: DeviceService
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: {
                deviceService.toggleFavorite(device)
            }) {
                HStack {
                    Image(systemName: device.isFavorite ? "star.slash" : "star.fill")
                    Text(device.isFavorite ? "取消收藏" : "收藏")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.yellow.opacity(0.2))
                .foregroundColor(.yellow)
                .cornerRadius(12)
            }
        }
    }
}

#Preview {
    DeviceListView()
        .environmentObject(DeviceService.shared)
        .environmentObject(ProductService.shared)
}
