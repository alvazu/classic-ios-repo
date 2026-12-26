# iOS 5.1.1 经典插件与官方 Cydia 源清单（实测可用）

本清单汇总了适用于 **iOS 5.1.1（`iphoneos-arm`，如 iPod touch 4 / iPhone 4 / iPad 1）** 的**官方与社区合法 Cydia 源**，以及每款经典免费/开源插件的准确 Package ID 与来源。所有源地址均经过实测验证在线。

---

## 一、必做前置：修复 iOS 5.1.1 的 SSL / HTTPS 根证书

iOS 5.1.1 发布于 2012 年，内置的根证书（如 Let's Encrypt `ISRG Root X1`）已过期或缺失。添加 GitHub Pages 或现代 HTTPS Cydia 源前，请先在设备的 **Safari** 中访问以下 **HTTP** 地址安装新版根证书描述文件：

| 证书源地址 | 说明 |
| :--- | :--- |
| `http://cydia.invoxiplaygames.uk/certificates/` | InvoxiPlayGames 维护的旧版 iOS 证书安装页（一键安装 ISRG Root X1 等常用根证书） |
| `http://tlsroot.litten.ca/` | LegacyJailbreak 社区推荐的现代根证书合集（DigiCert / Let's Encrypt / GlobalSign 等） |

安装完证书描述文件后重启 Cydia，即可正常刷新现代 HTTPS 源。

---

## 二、经实测在线的官方与社区 Cydia 源

| 源名称 | 源地址 | 定位与核心插件 |
| :--- | :--- | :--- |
| **Classic iOS 5 Repo（本源）** | `https://alvazu.github.io/classic-ios-repo/` | 开源（GPL-3.0）iOS 5.1.1 基础包镜像：`AppSync Unified 116.0`、`appinst 2.1.1`、`Apple File Conduit "2" 1.2`、`WinterBoard 0.9.3919` |
| **BigBoss（Cydia 默认自带）** | `http://apt.thebigboss.org/repofiles/cydia/` | 绝大多数经典免费插件仍可直接在 BigBoss 安装（见下表） |
| **Telesphoreo / Saurik（Cydia 默认自带）** | `http://apt.saurik.com/` | `WinterBoard`、`OpenSSH`、`Apple File Conduit "2"`、`Cydia Substrate`、`adv-cmds`、`network-cmds` |
| **Ryan Petrich Official Repo** | `https://rpetri.ch/repo/` | `Activator` 官方最新测试/正式版本及系统底层库 |
| **InvoxiPlayGames Repo** | `http://cydia.invoxiplaygames.uk/` | `Checkmate, Store!`（修复旧设备 App Store 下载已购应用）、`Cydia HTTPatch`、`TubeFixer`、`GSignInFix`、`iMessage RCE Patch` |
| **Skyglow Repo** | `http://cydia.skyglow.es/` | `NCSettings (v1.7.1)`、`TubeRepair`、`WeatherX`（修复自带天气与股市）、`MapsX`（修复自带地图）、`iTunesStoreX`、`TLSFix` |
| **Victor Lobe Repo (Veteris)** | `https://repo.victorlobe.me/` | `Veteris`（经典的 iOS 5/6 第三方应用商店客户端，需先安装 `AppSync Unified`）、`AppStoreFix`、`GoogleFix` |
| **LukeZGD Repo** | `https://lukezgd.github.io/repo/` | `AppSync Unified`、`appinst`、`iFile Crash Fix`、`Cydia Webview Modifier`、`Dropbear`、`EverUntether` |
| **Bag-XML Repo** | `https://cydia.bag-xml.com/` | `TubeRepair`（修复经典 YouTube 客户端）、`BlueTweety`、`ABMediaFixer` |
| **Momentum-Dev Repo** | `http://repo.mtmdev.org/` | 经典设备调试与系统工具（`gdb`、`A2DP Enabler` 等） |

---

## 三、经典 iOS 5.1.1 免费/开源插件速查表

以下插件均为**官方免费或开源**，可直接在对应官方源中搜索包名（Package ID）安装：

| 插件名称 | Package ID | 实测版本 | 获取来源 | 功能说明 |
| :--- | :--- | :--- | :--- | :--- |
| **SBSettings** | `sbsettings` | `6.0.5-1` | BigBoss（自带） | iOS 5 时代最经典的下拉快捷开关与进程管理工具 |
| **Activator** | `libactivator` | `1.9.13` | BigBoss / `rpetri.ch/repo` | 全系统手势与按键触发器（大量插件的底层依赖） |
| **NCSettings** | `com.jamied360.ncsettings` | `1.7.1` | `http://cydia.skyglow.es/` | 轻量优雅的通知中心快捷开关小部件（原 ModMyi 归档离线，Skyglow 在线提供） |
| **KillBackground** | `com.mathieubolard.killbackground` | `1.3.1-7` | BigBoss（自带） | 在多任务切换栏添加一键关闭全部后台应用按钮 |
| **FakeCarrier** | `com.mirrordev.fakecarrier` | `1.5` | BigBoss（自带） | 自定义状态栏左上角运营商/设备名称文字 |
| **BlurriedNCBackground** | `org.thebigboss.blurriedncbackground` | `3.0-1` | BigBoss（自带） | 将 iOS 5 通知中心背景改为半透明毛玻璃模糊效果 |
| **Backgrounder** | `backgrounder` | `1:1.1.0-1` | BigBoss（自带） | iOS 4/5 经典真后台多任务管理插件 |
| **iCleaner** | `org.altervista.exilecom.icleaner` | `7.10.0` | BigBoss（自带） | 官方免费版系统缓存与冗余文件清理工具（含 iOS 5 支持） |
| **Barrel** | `com.aaronash.barrel` | `1.9.0.2` | BigBoss（自带） | 主屏幕 3D 翻页特效（当前在 BigBoss 标记为免费） |
| **WinterBoard** | `winterboard` | `0.9.3919` | 本源 / Telesphoreo（自带） | 开源（GPL-3.0）经典主题引擎 |
| **AppSync Unified** | `ai.akemi.appsyncunified` | `116.0` | 本源 / `lukezgd.github.io/repo` | 开源（GPL-3.0）未签名 IPA 安装支持（iOS 5.0+） |
| **appinst** | `ai.akemi.appinst` | `2.1.1` | 本源 / `lukezgd.github.io/repo` | 开源（GPL-3.0）命令行 IPA 安装工具 |
| **Apple File Conduit "2"** | `com.saurik.afc2d` | `1.2` | 本源 / Telesphoreo（自带） | 开源（GPL-3.0）USB 完整文件系统访问 |
| **OpenSSH** | `openssh` | `6.7p1-13` | Telesphoreo（自带） | SSH 远程登录与 SFTP 文件传输（安装后请及时修改默认 `alpine` 密码） |

### 关于开源源码与历史上曾经收费的插件
- **DreamBoard**：原作者已以 GPL-3.0 开源（[wyndwarrior/DreamBoard](https://github.com/wyndwarrior/DreamBoard)），开发者可使用 Theos 自行编译。
- **历史上为 Cydia Store 商业付费的插件**（如 `Springtomize 2`、`Zephyr`、`Gridlock`、`Display Recorder`、`iFile` 付费授权版）：Cydia Store 已于 2018 年停止新购，BigBoss 上仅对曾经购买过账号的用户提供下载；本仓库不收录或链接任何破解版本。
  - 日常文件管理推荐搭配电脑端 **AFC2 (`com.saurik.afc2d`) + USB 文件管理器** 或 **OpenSSH + SFTP**；
  - 快捷切换/后台清理可使用上方完全免费的 **`SBSettings` + `NCSettings` + `Activator` + `KillBackground`** 组合。

---

## 四、2026 年复活 iOS 5.1.1 常用功能的推荐插件

除了经典美化与效率插件外，以下免费社区修复插件能让 iOS 5.1.1 在今天依然好用：

| 插件名称 | 获取源 | 功能说明 |
| :--- | :--- | :--- |
| **Veteris** | `https://repo.victorlobe.me/` | 专为 iOS 5/6 打造的经典应用商店，可直接在设备上搜索安装老版本应用（需配合本源的 `AppSync Unified`） |
| **Checkmate, Store!** | `http://cydia.invoxiplaygames.uk/` | 修复旧版 App Store 下载「已购项目」时提示不兼容的问题 |
| **TubeRepair** | `https://cydia.bag-xml.com/` 或 `http://cydia.skyglow.es/` | 配合自定义后端恢复 iOS 5/6 经典 YouTube 客户端播放功能 |
| **WeatherX & MapsX** | `http://cydia.skyglow.es/` | 恢复 iOS 5/6 自带天气、股市与地图组件的数据源 |
| **Cydia HTTPatch** | `http://cydia.invoxiplaygames.uk/` | 修复部分旧版 Cydia 网页与源加载异常 |
| **TLSFix** | `http://cydia.skyglow.es/` | 改善旧系统 TLS 握手兼容性 |
| **iFile Crash Fix** | `https://lukezgd.github.io/repo/` | 修复旧系统上部分文件操作引发的崩溃问题 |
