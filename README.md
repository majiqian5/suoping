# GameMusicBar（游戏音乐 / 状态悬浮卡片）

复刻自演示视频的 iOS rootless 无根越狱插件：在游戏（及任意前台 App）顶部全局悬浮一张黑色磨砂圆角卡片，集成音乐播放控制、系统状态显示、外观参数滑杆调节与主题色拾取。

## 一、功能对照（与视频一致）

### 主卡片（顶部居中悬浮，层级高于游戏画面）
- 深色半透明磨砂背景，大圆角；主题色可通过拾色器实时更换（视频中红色 / 灰色示例）。
- **状态行**：时钟 + 时间、电池 + 电量%、温度计 + 温度°、芯片 + 占用%，随系统状态每秒刷新。
- **收起态**：左侧圆形专辑封面，右侧歌名（粗体）+ 歌手（浅色）。
- **展开态**：紫色进度条 + 当前时间 / 总时长，上一曲 / 播放暂停 / 下一曲控制按钮。
- 点击卡片在「收起 ⇄ 展开」之间平滑切换。

### 设置面板（卡片下方弹出，深色半透明，右上角 ✕ 关闭）
标题「快速调节」，7 个滑杆，数值实时回写并持久化：

| 滑杆 | 取值范围 | 默认 | 说明 |
| --- | --- | --- | --- |
| 卡片宽度 | 80–600 pt | 386 | 主卡片宽度 |
| 卡片高度 | 30–150 % | 84 | 高度比例 |
| 文字大小 | 10–40 pt | 20 | 歌名 / 歌手字号 |
| 文字粗细 | 0–100 % | 66 | 映射字重 |
| 透明度 | 20–100 % | 75 | 背景不透明度 |
| 模糊度 | 0–100 % | 0 | 背景毛玻璃强度 |
| 卡片圆角 | 0–200 pt | 160 | 圆角半径 |

### 拾色器（右侧白色面板）
- 顶部色相渐变条，底部 10 个预设色块（红 / 黑 / 蓝 / 绿 / 黄 / 橙 / 紫 / 白 / 灰 / 粉）。
- 选色后主卡片背景主题色立即同步变更。

## 二、目录结构（Theos 工程）

```
GameMusicBar/
├── Makefile                         # Theos 编译脚本（rootless scheme）
├── README.md
├── layout/
│   ├── DEBIAN/control               # 包元信息
│   └── var/jb/                      # rootless 安装目标路径
│       ├── Library/MobileSubstrate/DynamicLibraries/
│       │   ├── GameMusicBar.plist   # 注入过滤配置
│       │   └── GameMusicBar.dylib   # 编译产物（make package 生成）
│       └── var/mobile/Library/Preferences/
│           └── com.gamemusicbar.settings.plist   # 默认参数
└── src/
    ├── Tweak.x                      # 注入入口
    └── GameMusicBar/
        ├── GMBConfig.h/.m           # 参数模型 + 持久化
        ├── GMBBarWindow.h/.m        # 主悬浮卡片窗口
        ├── GMBSettingsPanel.h/.m    # 设置滑杆面板
        └── GMBColorPicker.h/.m      # 主题色拾色器
```

## 三、编译打包（rootless）

> 需要已装好 Theos 的环境（越狱手机直接用，或 macOS / Linux 交叉编译机）。

```bash
# 1. 配置 Theos 环境变量（按你的实际路径）
export THEOS=~/theos

# 2. 在本工程根目录执行
cd GameMusicBar
make package

# 产物：./packages/GameMusicBar_1.0.0_iphoneos-arm64.deb
```

`Makefile` 已固定：
- `THEOS_PACKAGE_SCHEME = rootless`（适配无根越狱，安装到 `/var/jb/...`）
- 最低系统 iOS 15.0，架构 arm64 / arm64e
- 自动链接 UIKit / MediaPlayer / QuartzCore / CoreGraphics

## 四、安装

- 把 `packages/` 下的 deb 放入 Sileo / Zebra / Filza 安装，或：
```bash
dpkg -i GameMusicBar_1.0.0_iphoneos-arm64.deb
```
- 注销 / 重启 SpringBoard 后生效；音乐控制读取系统「音乐」App（MPMusicPlayerController）当前播放队列。

## 五、可扩展占位项（源码内已标注）

- **设备温度**：`GMBBarWindow.m` 的 `thermalText` 目前为占位值，越狱环境可接入热状态数据源（如 IOKit / 热状态接口）替换。
- **CPU 占用**：`cpuText` 为占位值，可改用 `host_processor_info` 采样真实占用率。
- **拾色器**：当前为色相条 + 预设块；如需视频里的 HSB 方形色盘，可在 `GMBColorPicker.m` 的色板区域接入自绘 HSB 网格。
- 插件默认不在 SpringBoard 桌面悬挂，仅在前台 App 中显示。

## 六、兼容性备注

- 目标：iOS 15.0+，arm64 / arm64e，rootless（Dopamine / palera1n 无根环境等）。
- 不依赖 roothide / rootful 路径；如在 rootful 环境使用，需把 `Makefile` 的 `THEOS_PACKAGE_SCHEME` 去掉并调整 `layout` 路径前缀。

## 七、Git 工作流

仓库默认分支 `main`，编译产物（`.theos/`、`packages/`、`*.deb`、`*.dylib`）已在 `.gitignore` 中忽略。

**克隆到本地 / 手机**
```bash
git clone <仓库地址> GameMusicBar
cd GameMusicBar
```

**把本地仓库推到自己的远程（GitHub / Gitee 等）**
```bash
git remote add origin <你的远程仓库地址>
git branch -M main
git push -u origin main
```

**日常改完提交**
```bash
git add -A
git commit -m "描述本次改动"
git push
```

**拉取最新改动后重新打包**
```bash
git pull
make package
```

