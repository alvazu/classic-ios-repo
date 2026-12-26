# Classic iOS 5 Cydia Repo

面向 **iOS 5.1.1（`iphoneos-arm`，如 iPod touch 4 / iPhone 4）** 的标准 Cydia APT 源仓库，包含：
1. **标准 Cydia APT 源与 GitHub Pages 架构**（`Packages`、`Packages.gz`、`Packages.bz2`、`Release`、适配 iOS 5 旧版 WebKit 的主页与 `depictions/` 详情页、以及自动构建脚本与 GitHub Actions）。
2. **合法开源（GPL-3.0）的 iOS 5.1.1 核心软件包**（`AppSync Unified 116.0`、`appinst 2.1.1`、`Apple File Conduit "2" 1.2`、`WinterBoard 0.9.3919`）。
3. **2026 年实测在线的 iOS 5.1.1 官方源与经典插件完整导航**（见 [SOURCES.md](./SOURCES.md)）。

> 本仓库仅收录具有明确开源许可、可合法分发的软件包，**不包含**任何收费插件的破解版或侵权内容。

---

## 一、在 iOS 5.1.1 设备上添加本源

### 1. 先安装新版根证书（解决 HTTPS 报错）
iOS 5.1.1 自带证书已过期，请在设备的 **Safari** 中打开以下任一 HTTP 链接安装最新根证书（例如 `ISRG Root X1`），然后重启 Cydia：
- `http://cydia.invoxiplaygames.uk/certificates/`
- `http://tlsroot.litten.ca/`

### 2. 添加本源到 Cydia
在 Cydia -> **管理 / 软件源** -> **编辑** -> **添加** 中输入：

```text
https://alvazu.github.io/classic-ios-repo/
```

或在设备 Safari 中直接访问 `https://alvazu.github.io/classic-ios-repo/`，点击页面中的 **「在 Cydia 中添加本源」** 以及下方的 **经典官方源一键添加按钮**。

---

## 二、本源已收录的开源软件包（`debs/`）

| 软件包 | Package ID | 版本 | 开源协议 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **AppSync Unified** | `ai.akemi.appsyncunified` | `116.0` | GPL-3.0 | 支持安装未签名/经典 IPA（iOS 5.0+，搭配 Veteris 必备） |
| **appinst** | `ai.akemi.appinst` | `2.1.1` | GPL-3.0 | 命令行 IPA 安装工具 |
| **Apple File Conduit "2"** | `com.saurik.afc2d` | `1.2` | GPL-3.0 | USB 完整根目录文件系统访问 |
| **WinterBoard** | `winterboard` | `0.9.3919` | GPL-3.0 | 经典 iOS 5 主题引擎 |

其余经典免费插件（`SBSettings`、`Activator`、`NCSettings`、`KillBackground`、`FakeCarrier`、`BlurriedNCBackground`、`Backgrounder`、`iCleaner`、`Barrel`、`OpenSSH`）以及 `Veteris`、`TubeRepair`、`Checkmate, Store!`、`WeatherX`、`MapsX` 等现代复活插件的在线官方源地址，请查阅 [SOURCES.md](./SOURCES.md)。

---

## 三、如何自助添加新的 `.deb` 软件包

本仓库已配置自动构建脚本与 GitHub Actions，只需两步即可扩展你的私人/开源 Cydia 源：

### 方式 A：直接提交 `.deb`（GitHub Actions 全自动重建并部署，已启用）
1. 将 `.deb` 软件包上传或 `git push` 到 `debs/` 目录（也可顺手在 `depictions/<PackageID>.html` 放自定义介绍页）；
2. `.github/workflows/build-repo.yml` 会自动触发：运行 `scripts/build-repo.sh` 更新 `Packages`、`Packages.gz`、`Packages.bz2`、`Release`、`depictions/` 与 `index.html`，自动回写提交到 `main`，并通过 `actions/deploy-pages` 立即发布到 https://alvazu.github.io/classic-ios-repo/。

### 方式 B：本地 WSL2 / Linux 手动构建
```bash
sudo apt-get install -y dpkg-dev bzip2 gzip python3
bash scripts/build-repo.sh
git add debs/ depictions/ index.html Packages Packages.gz Packages.bz2 Release
git commit -m "feat: add new iOS 5 package"
git push
```

---

## 目录结构

```text
classic-ios-repo/
├── CydiaIcon.png                  # 60x60 Cydia 源图标
├── index.html                     # 兼容 iOS 5 Safari 的源主页（自动同步软件包列表）
├── SOURCES.md                     # 实测可用的 iOS 5.1.1 官方源与经典插件完整清单
├── debs/                          # 开源 .deb 软件包目录
├── depictions/                    # 兼容 iOS 5 Cydia WebKit 的插件详情页
├── scripts/build-repo.sh          # APT 元数据与主页列表重建脚本
├── .github/workflows/build-repo.yml # GitHub Actions 自动重建与 Pages 部署工作流
├── Packages / Packages.gz / Packages.bz2
└── Release
```
