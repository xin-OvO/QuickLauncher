# QuickLauncher

基于 SwiftUI 的 macOS 快捷启动工具。  
通过为应用 / 文件 / 文件夹 / URL 配置简短「关键字」，自动生成对应的 `.app` 启动器，配合 Spotlight 使用，实现类似「wx → 微信」这一类快速启动体验。

---

## 功能特性

- 💡 **关键字映射**
  - 为任意应用 / 文件 / 文件夹 / URL 配置一个关键字（如 `wx` → WeChat）。
  - 自动在 `~/Applications/QuickLaunchers` 下生成对应的 `<keyword>.app`。

- 🔍 **配合 Spotlight 快速启动**
  - Spotlight 会索引这些 `.app`。
  - 在 Spotlight 中输入关键字（如 `wx`），即可直接启动映射目标。

- 📝 **图形界面管理映射**
  - 列表查看所有映射。
  - 支持新增、编辑、删除映射。
  - 可选择目标路径（App / 文件 / 文件夹）和可选的自定义图标（`.icns`）。

- 🔎 **查询与筛选**
  - 关键字模糊查询。
  - 按原文件名（目标路径的文件名）模糊查询。
  - 按类型筛选：应用 / 文件 / 文件夹 / URL。
  - 支持分页浏览映射列表（可配置每页条数）。

- 💾 **数据持久化**
  - 映射配置保存在 `~/Library/Application Support/QuickLauncher/shortcuts.json`。
  - 启动器 `.app` 存放在 `~/Applications/QuickLaunchers/`。

---

## 工作原理概述

1. 在界面中创建一条映射：
   - 填写关键字（例如 `wx`）。
   - 选择目标路径（例如 `/Applications/WeChat.app`）或输入 URL。
   - 可选：指定一个 `.icns` 图标。
2. 程序会在 `~/Applications/QuickLaunchers` 下生成一个 `<keyword>.app`：
   - `Contents/MacOS/run`：实际执行的脚本（使用 `zsh` 调用 `open` 打开目标）。
   - `Contents/Info.plist`：描述 app 的元信息、图标、可执行文件等。
   - `Contents/Resources/icon.icns`：可选的自定义图标。
3. Spotlight 自动索引这些 `.app`，之后在 Spotlight 搜索框中输入关键字即可快速启动对应目标。

---

## 项目结构与类说明

### 文件结构（核心部分）

```text
QuickLauncher/
├── QuickLauncherApp.swift         # App 入口（SwiftUI App）
├── ContentView.swift              # 主界面：列表 + 筛选 + 分页 + 弹窗调用
├── ShortcutType.swift             # 模型与存储：ShortcutType / ShortcutMapping / ShortcutStore
├── ShortcutEditorView.swift       # 新增 / 编辑映射的弹窗界面
├── AppBundleGenerator.swift       # .app 启动器生成与更新
└── Resources / Assets.xcassets    # 资源文件、默认 SwiftUI 工程文件等

