# Respring

- App 名称：**Respring**
- 作用:通过NeoSpring来实现无越狱注销
- 图标：12 辐条注销转圈，纯黑底 + 白色渐变辐条
- 主逻辑：`SpinnerViewController.swift`，用 WebKit 加载 `Web/index.html`
- CI：`.github/workflows/main.yml`，push 即自动编译出未签名 `.ipa`

## 目录结构

```
.
├── .github/workflows/main.yml          # GitHub Actions：自动编译 + 打包 ipa
├── .gitignore
├── project.yml                         # XcodeGen 工程描述（Xcode 工程由它生成）
├── README.md
└── Respring
    ├── Info.plist                      # 隐藏状态栏、强制全屏、竖屏锁定
    ├── AppDelegate.swift
    ├── SceneDelegate.swift
    ├── SpinnerViewController.swift     # 核心：全屏 WKWebView
    ├── Assets.xcassets
    │   ├── AppIcon.appiconset/AppIcon-1024.png
    │   └── LaunchBackground.colorset   # 启动图黑底，避免白屏闪一下
    └── Web
        └── index.html                  # ← NeoSpring核心
```

## 本地构建

工程文件不提交（`.gitignore` 里排除了 `Respring.xcodeproj/`），用 XcodeGen 生成：

```bash
brew install xcodegen
xcodegen generate          # 生成 Respring.xcodeproj
open Respring.xcodeproj    # 选自己的 Team 就能真机跑
```

改 bundle id：`project.yml` 里的 `PRODUCT_BUNDLE_IDENTIFIER`（默认 `com.respring.app`）。改完重新 `xcodegen generate`。

Debug 编译时 WebView 开了 `isInspectable`，Mac 上 Safari → 开发 → 你的设备 → Respring，可以直接审查和热调 HTML。

## 自动 CI

推到 GitHub 上就会跑（`main.yml` 触发条件：任意分支 push、PR、打 `v*` tag、手动 `Run workflow`）：

1. `macos-15` runner，选最新 Xcode
2. `brew install xcodegen` + `xcodegen generate`
3. `xcodebuild` 关掉签名编 Release（`CODE_SIGNING_ALLOWED=NO`）
4. 打包成 `Payload/Respring.app` → `Respring.ipa`
5. 上传 artifact：`Respring-unsigned-ipa`、`Respring-app`

打 tag 时额外把 ipa 挂到 GitHub Release：

```bash
git tag v1.0.0 && git push origin v1.0.0
```

## 装到手机上

CI 产物是**未签名 ipa**，不能直接双击安装：

- **TrollStore**：直接导入 ipa 安装（最省事，无需证书）
- **Sideloadly / AltStore / Esign**：用自己的 Apple ID 或证书重签后安装，免费证书 7 天有效
- **Xcode**：本地 `xcodegen generate` 后选 Team 直接 Run 到设备

## 说明

这个 App 是通过NeoSpring来重启SpringBoard，会真的重启 SpringBoard

## 原版

- [NeoSpring](https://github.com/rooootdev/neospring/)
