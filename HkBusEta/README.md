# 港巴到站 iOS 壳（WKWebView）

把现有单文件网页包成原生 iOS App：全屏 WKWebView 加载 `hk-bus-eta.html`，保留 localStorage / Service Worker（收藏与离线可用），支持定位与外部地图跳转。

## 构建方式（二选一）

### 方式 A：GitHub Actions 云端构建（不需要 Mac）
1. 在 GitHub 新建一个仓库，把本目录（`HkBusEta/` 整个目录，含 `.github/`）推上去。
2. 打开仓库的 **Actions** 页，会看到 **Build unsigned IPA** 自动运行（约 2–4 分钟）。
3. 跑完后到该次运行里下载 **HkBusEta-unsigned-ipa**（未签名 IPA）。

### 方式 B：本地 Xcode 构建（需要 Mac）
1. 用 Xcode 打开 `HkBusEta/HkBusEta.xcodeproj`。
2. 选 iPhone 模拟器或真机，⌘R 运行（模拟器不需要签名）。
3. 出 IPA：Product → Archive → Distribute App → Development/Ad Hoc。

## 自己签名安装（未签名 IPA → 装进 iPhone）
- **AltStore**（altstore.io，需电脑装 AltServer）：免费 Apple ID 签名，7 天有效，可续签。
- **Sideloadly**（sideloadly.io）：拖入 IPA，登录 Apple ID 安装。
- **爱思助手 / 牛蛙助手**（国内常用）：导入 IPA 自签安装。
- 有付费开发者账号则 Xcode 直接选 Team 签名即可。

## 说明
- `HkBusEta/hk-bus-eta.html` 就是应用本体；以后更新只需替换这个文件再重新构建。
- 实时数据需要联网；离线时展示已缓存内容。
- 定位用于「附近 / 最近站点」。
