import SwiftUI

@main
struct PodsStatsCloneApp: App {
    @StateObject private var deviceService = DeviceService.shared
    @StateObject private var membershipService = MembershipService.shared
    @StateObject private var productService = ProductService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(deviceService)
                .environmentObject(membershipService)
                .environmentObject(productService)
                .preferredColorScheme(.dark)
        }
    }
}
