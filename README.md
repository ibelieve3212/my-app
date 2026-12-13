# vipunlock

时尚社 / TopFashionMagazine VIP 解锁 tweak。

App 的 VIP 判定是纯本地的：全 App 是否"已购买"最终都走 `-getAdMark`（读
`NSUserDefaults` 键 `IAPPurchaseUserDefault`）。把实现它的类钩成恒返回 `YES`，
App 即认为永久 VIP —— 隐藏"购买VIP"按钮、跳过广告、放行积分墙内容。

## 钩点

| 类 | 方法 |
|---|---|
| `GDTAdManger` | `-getAdMark` / `-saveAdMark:` |
| `GoogleMobileAdsView` | `-getAdMark` / `-saveAdMark:` |
| `TouTiaoAdManager` | `-getAdMark` |
| `NSUserDefaults` | `-boolForKey:`（键名兜底） |

## 构建

推送到 `main` 后 GitHub Actions 自动编译，产物在 Artifacts：
- `vipunlock.dylib` —— 用 TrollFools 注入
- `vipunlock.deb` —— Theos 包

本地构建需 Theos + iOS SDK（Linux/macOS 或 WSL）。

## 注入（免越狱）

1. TrollStore 安装 TrollFools。
2. TrollFools → 选 时尚社 → 注入 → 选 `vipunlock.dylib`。
3. 完全杀掉 App 再重开。
