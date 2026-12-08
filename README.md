# PodsStats-Clone

🎧 **PodsStats 耳机使用统计应用** - 一比一复刻版

一款精美的 iOS 耳机使用统计应用，支持多品牌耳机管理、使用时长统计、年度回顾、会员系统等功能。

## ✨ 功能特性

### 🎵 设备管理
- 支持 574+ 款耳机产品（Apple、Sony、Bose、JBL、Samsung 等 24 个品牌）
- 自定义设备卡片颜色
- 设备收藏功能
- 电量显示（支持 AirPods 等设备）

### 📊 数据统计
- 今日佩戴时长统计
- 24小时使用分布图表
- 7日趋势分析
- 月度趋势追踪
- 设备使用排名

### 🎉 年度回顾
- 全年佩戴总时长
- 最常戴的耳机
- 戴得最久的月份
- 佩戴里程碑成就
- 精美回顾页面

### 💎 会员系统
- 6级会员等级（小猫 → 传说猫）
- 根据使用时长自动升级
- 解锁高级功能
- 会员权益展示

### 🎨 视觉特效
- 粒子动画效果
- 自定义背景色
- 渐变色彩设计
- 流畅交互动画

## 🛠 技术栈

- **SwiftUI** - 现代化 UI 框架
- **iOS 16.0+** - 最低支持版本
- **Swift 5.9** - 编程语言
- **XcodeGen** - 项目生成工具

## 📦 项目结构

```
PodsStats-Clone/
├── PodsStats-Clone/
│   ├── Models/              # 数据模型
│   │   ├── HeadphoneDevice.swift
│   │   ├── HeadphoneProduct.swift
│   │   ├── Membership.swift
│   │   └── Statistics.swift
│   ├── Services/            # 服务层
│   │   ├── DeviceService.swift
│   │   ├── MembershipService.swift
│   │   └── ProductService.swift
│   ├── Views/               # 视图层
│   │   ├── ContentView.swift
│   │   ├── DeviceListView.swift
│   │   ├── StatisticsView.swift
│   │   ├── AnnualRecapView.swift
│   │   └── ProfileView.swift
│   ├── Assets.xcassets/     # 资源文件
│   ├── Info.plist
│   └── PodsStatsCloneApp.swift
├── .github/workflows/       # GitHub Actions
│   └── build.yml
├── project.yml              # XcodeGen 配置
└── README.md
```

## 🚀 构建说明

### 本地构建

1. 安装 XcodeGen:
```bash
brew install xcodegen
```

2. 生成 Xcode 项目:
```bash
xcodegen generate
```

3. 打开项目:
```bash
open PodsStats-Clone.xcodeproj
```

4. 在 Xcode 中构建运行

### GitHub Actions 自动构建

本项目配置了 GitHub Actions，每次推送到 main 分支会自动编译 IPA 文件。

构建产物可在 Actions 页面的 Artifacts 中下载。

## 📱 界面预览

### 主要页面

1. **今日统计** - 显示今日佩戴时长、24小时分布、7日趋势
2. **设备列表** - 管理所有耳机设备
3. **统计图表** - 详细的数据分析和排名
4. **年度回顾** - 全年使用总结和里程碑
5. **个人中心** - 会员信息、设置、数据管理

## 🎯 会员等级

| 等级 | 名称 | 所需时长 |
|------|------|----------|
| 1 | 小猫会员 | 10 小时 |
| 2 | 中猫会员 | 50 小时 |
| 3 | 大猫会员 | 100 小时 |
| 4 | 超级猫会员 | 200 小时 |
| 5 | 终极猫会员 | 500 小时 |
| 6 | 传说猫会员 | 1000 小时 |

## 📄 许可证

本项目仅供学习参考使用。

## 🙏 致谢

灵感来源于 PodsStats 应用，感谢原作者的优秀设计。

---

**Made with ❤️ by PodsStats-Clone Team**
