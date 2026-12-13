# vipunlock

时尚社 / TopFashionMagazine VIP 解锁 tweak。

App 的 VIP 判定是纯本地的：全 App 是否"已购买"最终都走 `-getAdMark`（底层读
`NSUserDefaults` 键 `IAPPurchaseUserDefault`）。把实现它的类钩成恒返回 `YES`，
App 即认为永久 VIP —— 隐藏"购买VIP"按钮、跳过广告、放行积分墙内容。

## 钩点

不写死类名。加载时 `objc_getClassList` 枚举全部已注册类，逐个检查本类自己实现的
方法（`class_copyMethodList`，不含继承）：

| 匹配到的选择子 | 替换为 |
|---|---|
| `-getAdMark` | 恒返回 `YES` |
| `-saveAdMark:` | 空操作（防止 StoreKit 回调覆盖标记） |
| `NSUserDefaults -boolForKey:` / `-objectForKey:` | 键名 `IAPPurchaseUserDefault` 时恒真（兜底） |

这样实现类有几个都无所谓，App 将来新增实现也会自动覆盖。

启动后 2 秒再扫一遍，覆盖那些晚加载的 framework 里的类。

## 构建

推送到 `main` 后 GitHub Actions（`macos-latest`）自动编译，产物在 Artifacts：
- `vipunlock.dylib` —— 用 TrollFools 注入

本地构建需 Theos + iOS SDK（macOS 或 WSL）。

## 注入（免越狱）

1. TrollStore 安装 TrollFools。
2. TrollFools → 选 时尚社 → 注入 → 选 `vipunlock.dylib`。
3. 完全杀掉 App 再重开。
