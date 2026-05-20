# TranslateOCR - macOS 划词翻译/OCR 工具

一个基于 Swift 开发的 macOS 桌面工具，支持屏幕区域选择、OCR 文字识别和翻译功能。

## 功能特性

- 🖥️ **屏幕区域选择**：按住快捷键后用鼠标框选屏幕任意区域
- 🔍 **本地 OCR 识别**：使用 Apple Vision 框架进行高精度文字识别
- 🌐 **翻译功能**：自动识别语言并翻译成中文
- 📢 **语音朗读**：支持朗读原文和译文
- 📋 **一键复制**：快速复制原文或译文
- ⌨️ **全局快捷键**：使用 `⌥⌘T` (Option+Command+T) 快速启动
- 📊 **状态栏菜单**：始终在菜单栏运行，点击即可使用

## 系统要求

- macOS 14.0 (Sonoma) 或更高版本
- Xcode 15.0 或更高版本

## 编译和运行

### 方法一：使用 Xcode (推荐)

1. 打开 Xcode，创建新的 macOS App 项目
2. 将 `Sources/` 目录下的所有 Swift 文件添加到项目中
3. 将 `Info.plist` 内容复制到项目的 Info.plist 中
4. 确保项目设置中 "Deployment Target" 设置为 macOS 14.0 或更高
5. 按 `Cmd+R` 运行项目

### 方法二：手动编译

```bash
# 编译所有 Swift 文件
swiftc -o TranslateOCR Sources/*.swift -framework Cocoa -framework Vision -framework AVFoundation -framework SwiftUI

# 创建 App 包
mkdir -p TranslateOCR.app/Contents/MacOS
mkdir -p TranslateOCR.app/Contents/Resources
cp TranslateOCR TranslateOCR.app/Contents/MacOS/
cp Info.plist TranslateOCR.app/Contents/
echo -n "APPL????" > TranslateOCR.app/Contents/PkgInfo

# 运行
open TranslateOCR.app
```

## 使用说明

### 1. 首次启动

首次启动时，应用会出现在菜单栏（显示 🌍 图标）。

### 2. 授予权限

应用需要以下权限才能正常工作：

- **屏幕录制权限**：用于截取屏幕图像进行 OCR 识别
- **辅助功能权限**：用于监听全局快捷键

请在弹出的系统提示中点击"允许"，或手动前往：
`系统设置 > 隐私与安全性` 中授予相应权限。

### 3. 开始使用

#### 方式一：使用快捷键

1. 按 `⌥⌘T` (Option+Command+T)
2. 鼠标变成十字光标
3. 按住鼠标左键框选要识别的屏幕区域
4. 松开鼠标后自动进行 OCR 和翻译

#### 方式二：使用状态栏菜单

1. 点击菜单栏的 🌍 图标
2. 选择"划词翻译/OCR"
3. 框选屏幕区域

### 4. 翻译结果窗口

翻译完成后会弹出结果窗口，包含：

- **原文**：OCR 识别出的原始文字
- **译文**：翻译后的结果（当前翻译到中文）
- 🔊 **朗读按钮**：分别朗读原文和译文
- 📋 **复制按钮**：分别复制原文和译文

## 项目结构

```
.
├── Sources/
│   ├── TranslateOCRApp.swift    # 主应用入口和 AppDelegate
│   ├── ScreenCaptureWindow.swift # 屏幕截图窗口
│   ├── OCRManager.swift          # OCR 识别管理器
│   ├── TranslationManager.swift  # 翻译管理器
│   └── TranslateWindow.swift     # 翻译结果窗口
├── Package.swift                 # Swift Package Manager 配置
├── Info.plist                    # 应用配置文件
├── build.sh                      # 构建脚本
└── README.md
```

## 技术实现

### OCR 识别

使用 Apple 的 `Vision` 框架中的 `VNRecognizeTextRequest` 进行本地文字识别，支持：
- 高精度识别模式
- 语言自动校正
- 多语言支持

### 屏幕截图

使用 `CGDisplayCreateImageForRect` 进行屏幕截图，配合自定义的 `NSWindow` 实现区域选择。

### 翻译功能

当前版本展示 OCR 识别的原文。如需完整翻译功能，可以：
1. 接入系统 Translate 框架 (macOS 14+)
2. 接入第三方翻译 API（如 Google Translate、DeepL 等）

## 注意事项

1. **权限问题**：如果无法截图，请检查系统设置中的屏幕录制权限
2. **快捷键冲突**：如果 `⌥⌘T` 无法使用，请检查是否与其他应用快捷键冲突
3. **OCR 准确性**：OCR 识别效果取决于图像质量和文字清晰度

## 许可证

MIT License
