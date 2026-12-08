import Foundation
import SwiftUI
import Combine

// MARK: - 产品搜索服务
class ProductService: ObservableObject {
    static let shared = ProductService()
    
    @Published var products: [HeadphoneProduct] = []
    @Published var isLoading = false
    @Published var searchText = ""
    
    private let catalogURL = "https://raw.githubusercontent.com/podsstats/catalog/main/HeadphoneArtworkCatalog.json"
    
    private init() {
        // 优先加载本地产品目录
        if let localProducts = loadLocalCatalog() {
            products = localProducts
        } else {
            // 降级到内置产品目录
            products = HeadphoneProduct.builtInProducts
        }
    }
    
    // MARK: - 加载本地产品目录
    
    private func loadLocalCatalog() -> [HeadphoneProduct]? {
        guard let url = Bundle.main.url(forResource: "HeadphoneArtworkCatalog", withExtension: "json") else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let catalog = try decoder.decode(HeadphoneProductCatalog.self, from: data)
            print("✅ 成功加载本地产品目录: \(catalog.products.count) 款耳机")
            return catalog.products
        } catch {
            print("❌ 加载本地产品目录失败: \(error)")
            return nil
        }
    }
    
    // MARK: - 搜索产品
    
    var filteredProducts: [HeadphoneProduct] {
        if searchText.isEmpty {
            return products
        }
        return products.filter { $0.matches(query: searchText) }
    }
    
    func searchProducts(query: String) -> [HeadphoneProduct] {
        guard !query.isEmpty else { return products }
        return products.filter { $0.matches(query: query) }
    }
    
    // MARK: - 按品牌分组
    
    func getProductsGroupedByBrand() -> [String: [HeadphoneProduct]] {
        return Dictionary(grouping: products, by: { $0.brand })
    }
    
    func getBrands() -> [String] {
        let brands = Set(products.map { $0.brand })
        return brands.sorted()
    }
    
    func getProductsByBrand(_ brand: String) -> [HeadphoneProduct] {
        return products.filter { $0.brand == brand }
    }
    
    // MARK: - 根据产品 ID 查找
    
    func getProduct(byId id: String) -> HeadphoneProduct? {
        return products.first { $0.id == id }
    }
    
    // MARK: - 创建新设备
    
    func createDevice(from product: HeadphoneProduct) -> HeadphoneDevice {
        return HeadphoneDevice(
            name: product.displayName,
            brand: product.brand,
            model: product.name,
            productId: product.id,
            imageURL: product.imageURL
        )
    }
    
    // MARK: - 热门品牌
    
    func getPopularBrands() -> [String] {
        let brandCounts = Dictionary(grouping: products, by: { $0.brand })
            .mapValues { $0.count }
        return brandCounts.sorted { $0.value > $1.value }
            .prefix(10)
            .map { $0.key }
    }
    
    // MARK: - 品牌图标
    
    func getBrandIcon(for brand: String) -> String {
        switch brand.lowercased() {
        case "apple": return "apple.logo"
        case "sony": return "headphones"
        case "bose": return "headphones"
        case "samsung": return "headphones"
        case "huawei": return "headphones"
        case "xiaomi": return "headphones"
        case "oppo": return "headphones"
        case "vivo": return "headphones"
        case "beats": return "beats.headphones"
        case "jbl": return "headphones"
        case "shokz": return "headphones"
        case "sennheiser": return "headphones"
        case "audio-technica": return "headphones"
        case "bang & olufsen": return "headphones"
        case "nothing": return "headphones"
        case "razer": return "headphones"
        case "edifier": return "headphones"
        case "baseus": return "headphones"
        case "realme": return "headphones"
        case "moondrop": return "headphones"
        default: return "headphones"
        }
    }
    
    // MARK: - 品牌颜色
    
    func getBrandColor(for brand: String) -> Color {
        switch brand.lowercased() {
        case "apple": return .gray
        case "sony": return .black
        case "bose": return .init(hex: "003366") ?? .blue
        case "samsung": return .init(hex: "1428A0") ?? .blue
        case "huawei": return .red
        case "xiaomi": return .orange
        case "oppo": return .green
        case "vivo": return .blue
        case "beats": return .red
        case "jbl": return .orange
        case "shokz": return .init(hex: "FF6B00") ?? .orange
        case "sennheiser": return .black
        case "audio-technica": return .init(hex: "E60012") ?? .red
        case "bang & olufsen": return .init(hex: "8B7355") ?? .brown
        case "nothing": return .black
        case "razer": return .init(hex: "44D62E") ?? .green
        case "edifier": return .init(hex: "E60012") ?? .red
        case "baseus": return .init(hex: "0066CC") ?? .blue
        case "realme": return .init(hex: "FFC800") ?? .yellow
        case "moondrop": return .init(hex: "9370DB") ?? .purple
        default: return .gray
        }
    }
}

// MARK: - 耳机搜索视图
struct HeadphoneSearchView: View {
    @EnvironmentObject var productService: ProductService
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var selectedBrand: String? = nil
    
    var onSelect: (HeadphoneProduct) -> Void
    
    var filteredProducts: [HeadphoneProduct] {
        var results = productService.products
        if !searchText.isEmpty {
            results = results.filter { $0.matches(query: searchText) }
        }
        if let brand = selectedBrand {
            results = results.filter { $0.brand == brand }
        }
        return results
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 搜索栏
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("搜索耳机品牌或型号", text: $searchText)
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
                
                // 品牌筛选
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        BrandChip(title: "全部", isSelected: selectedBrand == nil) {
                            selectedBrand = nil
                        }
                        ForEach(productService.getPopularBrands(), id: \.self) { brand in
                            BrandChip(title: brand, isSelected: selectedBrand == brand) {
                                selectedBrand = brand
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
                
                // 产品列表
                List {
                    ForEach(filteredProducts) { product in
                        Button(action: {
                            onSelect(product)
                            dismiss()
                        }) {
                            ProductRow(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("选择耳机")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct BrandChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

struct ProductRow: View {
    let product: HeadphoneProduct
    @EnvironmentObject var productService: ProductService
    
    var body: some View {
        HStack(spacing: 12) {
            // 品牌图标
            Image(systemName: productService.getBrandIcon(for: product.brand))
                .font(.title2)
                .foregroundColor(productService.getBrandColor(for: product.brand))
                .frame(width: 44, height: 44)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            
            // 产品信息
            VStack(alignment: .leading, spacing: 4) {
                Text(product.displayName)
                    .font(.body)
                    .foregroundColor(.primary)
                
                Text(product.brand)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
