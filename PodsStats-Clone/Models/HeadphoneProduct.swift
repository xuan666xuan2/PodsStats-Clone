import Foundation

// MARK: - 耳机产品目录模型（对应 HeadphoneArtworkCatalog.json）
struct HeadphoneProductCatalog: Codable {
    let version: Int
    let products: [HeadphoneProduct]
}

struct HeadphoneProduct: Identifiable, Codable, Hashable {
    let id: String
    let brand: String
    let name: String
    let aliases: [String]
    let imageURL: String?
    let manualOnly: Bool?
    
    var displayName: String {
        "\(brand) \(name)"
    }
    
    var searchKeywords: [String] {
        [id, brand, name] + aliases
    }
    
    func matches(query: String) -> Bool {
        let lowerQuery = query.lowercased()
        return searchKeywords.contains { $0.lowercased().contains(lowerQuery) }
    }
}

// MARK: - 内置产品目录（精选热门产品）
extension HeadphoneProduct {
    static let builtInProducts: [HeadphoneProduct] = [
        // Apple
        HeadphoneProduct(id: "apple-airpods-5", brand: "Apple", name: "AirPods 5", aliases: ["AirPods 5", "AirPods 第五代"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-pro-2-usbc", brand: "Apple", name: "AirPods Pro 2 (USB-C)", aliases: ["AirPods Pro 2 USB-C", "AirPods Pro 第二代 USB-C"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-pro-2-lightning", brand: "Apple", name: "AirPods Pro 2 (Lightning)", aliases: ["AirPods Pro 2 Lightning", "AirPods Pro 第二代 Lightning"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-max-1", brand: "Apple", name: "AirPods Max 1", aliases: ["AirPods Max", "AirPods Max 第一代"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-max-2", brand: "Apple", name: "AirPods Max 2 (USB-C)", aliases: ["AirPods Max USB-C", "AirPods Max 第二代"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-4", brand: "Apple", name: "AirPods 4", aliases: ["AirPods 4", "AirPods 第四代"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "apple-airpods-4-anc", brand: "Apple", name: "AirPods 4 (主动降噪)", aliases: ["AirPods 4 ANC", "AirPods 4 降噪版"], imageURL: nil, manualOnly: false),
        
        // Sony
        HeadphoneProduct(id: "sony-wf-1000xm5", brand: "Sony", name: "WF-1000XM5", aliases: ["索尼 WF-1000XM5", "Sony WF1000XM5"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "sony-wh-1000xm5", brand: "Sony", name: "WH-1000XM5", aliases: ["索尼 WH-1000XM5", "Sony WH1000XM5"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "sony-wf-1000xm4", brand: "Sony", name: "WF-1000XM4", aliases: ["索尼 WF-1000XM4", "Sony WF1000XM4"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "sony-wh-1000xm4", brand: "Sony", name: "WH-1000XM4", aliases: ["索尼 WH-1000XM4", "Sony WH1000XM4"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "sony-linkbud-s", brand: "Sony", name: "LinkBuds S", aliases: ["索尼 LinkBuds S", "Sony LinkBuds S"], imageURL: nil, manualOnly: false),
        
        // Bose
        HeadphoneProduct(id: "bose-qc-ultra-earbuds", brand: "Bose", name: "QuietComfort Ultra Earbuds", aliases: ["Bose QC Ultra 耳塞", "Bose 消噪耳塞 Ultra"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "bose-qc-ultra-headphones", brand: "Bose", name: "QuietComfort Ultra Headphones", aliases: ["Bose QC Ultra 头戴", "Bose 消噪耳机 Ultra"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "bose-qc-earbuds-ii", brand: "Bose", name: "QuietComfort Earbuds II", aliases: ["Bose QC 耳塞 II", "Bose 消噪耳塞 II"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "bose-qc45", brand: "Bose", name: "QuietComfort 45", aliases: ["Bose QC45", "Bose 消噪耳机 45"], imageURL: nil, manualOnly: false),
        
        // JBL
        HeadphoneProduct(id: "jbl-tune-230nc", brand: "JBL", name: "Tune 230NC TWS", aliases: ["JBL Tune 230NC"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "jbl-tune-125tws", brand: "JBL", name: "Tune 125TWS", aliases: ["JBL Tune 125TWS"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "jbl-live-pro-2", brand: "JBL", name: "Live Pro 2 TWS", aliases: ["JBL Live Pro 2"], imageURL: nil, manualOnly: false),
        
        // Samsung
        HeadphoneProduct(id: "samsung-galaxy-buds3-pro", brand: "Samsung", name: "Galaxy Buds3 Pro", aliases: ["三星 Galaxy Buds3 Pro", "Galaxy Buds 3 Pro"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "samsung-galaxy-buds3", brand: "Samsung", name: "Galaxy Buds3", aliases: ["三星 Galaxy Buds3", "Galaxy Buds 3"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "samsung-galaxy-buds2-pro", brand: "Samsung", name: "Galaxy Buds2 Pro", aliases: ["三星 Galaxy Buds2 Pro", "Galaxy Buds 2 Pro"], imageURL: nil, manualOnly: false),
        
        // Huawei
        HeadphoneProduct(id: "huawei-freepods-pro-2", brand: "Huawei", name: "FreeBuds Pro 2", aliases: ["华为 FreeBuds Pro 2", "FreeBuds Pro2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "huawei-freepods-pro-3", brand: "Huawei", name: "FreeBuds Pro 3", aliases: ["华为 FreeBuds Pro 3", "FreeBuds Pro3"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "huawei-freepods-5i", brand: "Huawei", name: "FreeBuds 5i", aliases: ["华为 FreeBuds 5i"], imageURL: nil, manualOnly: false),
        
        // Xiaomi
        HeadphoneProduct(id: "xiaomi-buds-4-pro", brand: "Xiaomi", name: "Buds 4 Pro", aliases: ["小米 Buds 4 Pro", "Xiaomi Buds 4 Pro"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "xiaomi-buds-4", brand: "Xiaomi", name: "Buds 4", aliases: ["小米 Buds 4", "Xiaomi Buds 4"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "redmi-buds-5-pro", brand: "Xiaomi", name: "Redmi Buds 5 Pro", aliases: ["红米 Buds 5 Pro"], imageURL: nil, manualOnly: false),
        
        // OPPO
        HeadphoneProduct(id: "oppo-enco-x2", brand: "OPPO", name: "Enco X2", aliases: ["OPPO Enco X2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "oppo-enco-x3", brand: "OPPO", name: "Enco X3", aliases: ["OPPO Enco X3"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "oppo-enco-air-pro-3", brand: "OPPO", name: "Enco Air Pro 3", aliases: ["OPPO Enco Air Pro 3"], imageURL: nil, manualOnly: false),
        
        // vivo
        HeadphoneProduct(id: "vivo-tws-4-hifi", brand: "vivo", name: "TWS 4 Hi-Fi", aliases: ["vivo TWS 4 HiFi", "vivo TWS4 HiFi"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "vivo-tws-4", brand: "vivo", name: "TWS 4", aliases: ["vivo TWS 4", "vivo TWS4"], imageURL: nil, manualOnly: false),
        
        // Beats
        HeadphoneProduct(id: "beats-fit-pro", brand: "Beats", name: "Fit Pro", aliases: ["Beats Fit Pro"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "beats-studio-buds-plus", brand: "Beats", name: "Studio Buds +", aliases: ["Beats Studio Buds Plus", "Beats Studio Buds+"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "beats-studio-pro", brand: "Beats", name: "Studio Pro", aliases: ["Beats Studio Pro"], imageURL: nil, manualOnly: false),
        
        // Shokz
        HeadphoneProduct(id: "shokz-openrun-pro-2", brand: "Shokz", name: "OpenRun Pro 2", aliases: ["韶音 OpenRun Pro 2", "Shokz OpenRun Pro 2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "shokz-openrun-pro", brand: "Shokz", name: "OpenRun Pro", aliases: ["韶音 OpenRun Pro", "Shokz OpenRun Pro"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "shokz-openfit", brand: "Shokz", name: "OpenFit", aliases: ["韶音 OpenFit", "Shokz OpenFit"], imageURL: nil, manualOnly: false),
        
        // MOONDROP
        HeadphoneProduct(id: "moondrop-variations", brand: "MOONDROP", name: "Variations", aliases: ["水月雨 Variations", "Variations"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "moondrop-kato", brand: "MOONDROP", name: "KATO", aliases: ["水月雨 KATO", "KATO"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "moondrop-aria-2", brand: "MOONDROP", name: "Aria 2", aliases: ["水月雨 Aria 2", "Aria 2"], imageURL: nil, manualOnly: false),
        
        // Sennheiser
        HeadphoneProduct(id: "sennheiser-momentum-tw-4", brand: "Sennheiser", name: "Momentum TW 4", aliases: ["森海塞尔 Momentum TW 4", "Momentum True Wireless 4"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "sennheiser-momentum-tw-3", brand: "Sennheiser", name: "Momentum TW 3", aliases: ["森海塞尔 Momentum TW 3", "Momentum True Wireless 3"], imageURL: nil, manualOnly: false),
        
        // Nothing
        HeadphoneProduct(id: "nothing-cm-a1", brand: "Nothing", name: "CMF Buds Pro 2", aliases: ["Nothing CMF Buds Pro 2", "CMF Buds Pro 2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "nothing-ear-2", brand: "Nothing", name: "Ear (2)", aliases: ["Nothing Ear 2", "Nothing Ear (2)"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "nothing-ear-a", brand: "Nothing", name: "Ear (a)", aliases: ["Nothing Ear (a)", "Nothing Ear A"], imageURL: nil, manualOnly: false),
        
        // Razer
        HeadphoneProduct(id: "razer-hammerhead-pro-v2", brand: "Razer", name: "Hammerhead Pro V2", aliases: ["雷蛇 Hammerhead Pro V2", "Razer Hammerhead Pro V2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "razer-hammerhead-v2", brand: "Razer", name: "Hammerhead V2 X", aliases: ["雷蛇 Hammerhead V2 X", "Razer Hammerhead V2 X"], imageURL: nil, manualOnly: false),
        
        // Edifier
        HeadphoneProduct(id: "edifier-neobuds-pro-2", brand: "Edifier", name: "NeoBuds Pro 2", aliases: ["漫步者 NeoBuds Pro 2", "Edifier NeoBuds Pro 2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "edifier-neobuds-s", brand: "Edifier", name: "NeoBuds S", aliases: ["漫步者 NeoBuds S", "Edifier NeoBuds S"], imageURL: nil, manualOnly: false),
        
        // Baseus
        HeadphoneProduct(id: "baseus-bowie-m2s", brand: "Baseus", name: "Bowie M2s", aliases: ["倍思 Bowie M2s", "Baseus Bowie M2s"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "baseus-bowie-e11", brand: "Baseus", name: "Bowie E11", aliases: ["倍思 Bowie E11", "Baseus Bowie E11"], imageURL: nil, manualOnly: false),
        
        // realme
        HeadphoneProduct(id: "realme-buds-air-5-pro", brand: "realme", name: "Buds Air 5 Pro", aliases: ["真我 Buds Air 5 Pro", "realme Buds Air 5 Pro"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "realme-buds-air-5", brand: "realme", name: "Buds Air 5", aliases: ["真我 Buds Air 5", "realme Buds Air 5"], imageURL: nil, manualOnly: false),
        
        // Audio-Technica
        HeadphoneProduct(id: "audio-technica-ath-m50xbt2", brand: "Audio-Technica", name: "ATH-M50xBT2", aliases: ["铁三角 ATH-M50xBT2", "Audio-Technica ATH-M50xBT2"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "audio-technica-ath-twx7", brand: "Audio-Technica", name: "ATH-TWX7", aliases: ["铁三角 ATH-TWX7", "Audio-Technica ATH-TWX7"], imageURL: nil, manualOnly: false),
        
        // Bang & Olufsen
        HeadphoneProduct(id: "bang-olufsen-beoplay-eleven", brand: "Bang & Olufsen", name: "Beoplay Eleven", aliases: ["B&O Beoplay Eleven", "Bang & Olufsen Beoplay Eleven"], imageURL: nil, manualOnly: false),
        HeadphoneProduct(id: "bang-olufsen-beoplay-e8", brand: "Bang & Olufsen", name: "Beoplay E8 4.0", aliases: ["B&O Beoplay E8", "Bang & Olufsen Beoplay E8"], imageURL: nil, manualOnly: false),
    ]
}
