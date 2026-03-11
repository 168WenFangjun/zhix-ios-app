<div align="center">

```
███████╗██╗  ██╗██╗██╗  ██╗
╚══███╔╝██║  ██║██║╚██╗██╔╝
  ███╔╝ ███████║██║ ╚███╔╝
 ███╔╝  ██╔══██║██║ ██╔██╗
███████╗██║  ██║██║██╔╝ ██╗
╚══════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═╝
```

### 极志社区 · iOS 客户端

**你的内容，你的主场。**

---

[![作者主页](https://img.shields.io/badge/🔥_作者是谁？点进来就知道了-→-FF3B30?style=for-the-badge)](https://www.macfans.app/soft-embrace-edit/)
&nbsp;
[![Author](https://img.shields.io/badge/🌐_Who_built_this%3F_Find_out_→-6C63FF?style=for-the-badge)](https://www.macfans.app/soft-embrace-edit/)

---

</div>

---

## 🇨🇳 中文版

<br>

<div align="center">

**不是所有 App 都叫极志。**

这里没有废话，只有代码和态度。  
Swift + SwiftUI 原生驱动，TestFlight 分发，为认真的人而建。

</div>

<br>

### 🧱 技术栈

<div align="center">

![Swift](https://img.shields.io/badge/Swift_5.9-FA7343?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?style=for-the-badge&logo=swift&logoColor=white)
![MVVM](https://img.shields.io/badge/MVVM-1C1C1E?style=for-the-badge&logo=apple&logoColor=white)
![URLSession](https://img.shields.io/badge/URLSession-1C1C1E?style=for-the-badge&logo=apple&logoColor=white)
![PassKit](https://img.shields.io/badge/Apple_Pay_(PassKit)-000000?style=for-the-badge&logo=applepay&logoColor=white)
![TestFlight](https://img.shields.io/badge/TestFlight-0D96F6?style=for-the-badge&logo=apple&logoColor=white)
![App Store](https://img.shields.io/badge/App_Store-0D96F6?style=for-the-badge&logo=appstore&logoColor=white)

</div>

<br>

### 📁 项目结构

```
ios-app/
└── ZhiX/
    ├── Models/           # 数据模型
    ├── Views/            # 视图层
    │   ├── WelcomeView.swift
    │   ├── LoginView.swift
    │   ├── RegisterView.swift
    │   ├── ContentView.swift
    │   ├── ArticleListView.swift
    │   ├── ArticleDetailView.swift
    │   ├── SearchView.swift
    │   └── PaymentViews.swift
    ├── ViewModels/       # 视图模型
    ├── Services/         # 网络服务层
    ├── Utils/            # 工具类
    └── ZhiXApp.swift     # 入口
```

<br>

### ⚡ 三步跑起来

```bash
cd ios-app
open ZhiX.xcodeproj
# 在 Xcode 中选择模拟器或真机，按 ⌘R 运行
```

后端地址配置（`Services/APIService.swift`）：

```swift
let baseURL = "http://localhost:8080"
let paymentURL = "http://localhost:8081"
```

> 需要 Xcode 15+，iOS 16+ 设备或模拟器

<br>

### 🎯 能干什么

```
✦ SwiftUI 原生界面，流畅丝滑
✦ 深色模式，护眼模式，随心切换
✦ 三级权限体系：管理员 · 用户 · 游客
✦ 文章浏览、全文搜索，内容触手可及
✦ 点赞 · 收藏，互动不缺席
✦ Apple Pay 原生支付，一触即付
✦ 离线缓存，断网也能读
✦ 推送通知，重要内容不错过
```

<br>

### 🚀 部署

通过 GitHub Actions 自动打包，推送即触发 TestFlight 分发。

<br>

---

<div align="center">

**这个项目背后的人，比你想象的更有意思。**

[![👀 去看看作者在搞什么](https://img.shields.io/badge/👀_去看看作者在搞什么_→_macfans.app-FF3B30?style=for-the-badge)](https://www.macfans.app/soft-embrace-edit/)

</div>

---

<br>

## 🇺🇸 English Version

<br>

<div align="center">

**Not just another app. This one has a soul.**

Swift 5.9 · SwiftUI · Built for people who mean it.

</div>

<br>

### 🧱 Tech Stack

<div align="center">

![Swift](https://img.shields.io/badge/Swift_5.9-FA7343?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?style=for-the-badge&logo=swift&logoColor=white)
![MVVM](https://img.shields.io/badge/MVVM-1C1C1E?style=for-the-badge&logo=apple&logoColor=white)
![URLSession](https://img.shields.io/badge/URLSession-1C1C1E?style=for-the-badge&logo=apple&logoColor=white)
![PassKit](https://img.shields.io/badge/Apple_Pay_(PassKit)-000000?style=for-the-badge&logo=applepay&logoColor=white)
![TestFlight](https://img.shields.io/badge/TestFlight-0D96F6?style=for-the-badge&logo=apple&logoColor=white)
![App Store](https://img.shields.io/badge/App_Store-0D96F6?style=for-the-badge&logo=appstore&logoColor=white)

</div>

<br>

### 📁 Project Structure

```
ios-app/
└── ZhiX/
    ├── Models/           # Data models
    ├── Views/            # SwiftUI views
    │   ├── WelcomeView.swift
    │   ├── LoginView.swift
    │   ├── RegisterView.swift
    │   ├── ContentView.swift
    │   ├── ArticleListView.swift
    │   ├── ArticleDetailView.swift
    │   ├── SearchView.swift
    │   └── PaymentViews.swift
    ├── ViewModels/       # View models
    ├── Services/         # Network layer
    ├── Utils/            # Helpers
    └── ZhiXApp.swift     # Entry point
```

<br>

### ⚡ Up in 3 Steps

```bash
cd ios-app
open ZhiX.xcodeproj
# Select a simulator or device, press ⌘R to run
```

API config (`Services/APIService.swift`):

```swift
let baseURL = "http://localhost:8080"
let paymentURL = "http://localhost:8081"
```

> Requires Xcode 15+, iOS 16+ device or simulator

<br>

### 🎯 What It Does

```
✦ Native SwiftUI — smooth and responsive
✦ Dark mode & eye-care mode built in
✦ Role-based access: Admin · User · Guest
✦ Article browsing and full-text search
✦ Like & bookmark interactions
✦ Apple Pay — tap and done
✦ Offline cache — read without signal
✦ Push notifications — never miss a thing
```

<br>

### 🚀 Deployment

Auto-packaged via GitHub Actions on every push, distributed through TestFlight.

<br>

---

<div align="center">

**The person behind this project is worth knowing.**

[![🔗 Step Into the Author's World →](https://img.shields.io/badge/🔗_Step_Into_the_Author's_World_→-6C63FF?style=for-the-badge)](https://www.macfans.app/soft-embrace-edit/)

</div>

---

<div align="center">
<br>

`// made with focus · ZhiX Team`

</div>
