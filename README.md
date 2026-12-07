# 冰雪传奇 H5：游戏代码与完整资源

基于 [vhours/ice-mir](https://github.com/vhours/ice-mir) 整理，包含现有 Lua 玩法、PHP 注册登录及管理代码、网页客户端 JS/TS、EXML 界面、配置、初始化 SQL 和运行所需的原服务端程序。**地图、美术、音频等资源全部提供，代码与资源一起下载才是完整项目。**

本仓库不含 Windows 一键启动器、个人存档或虚拟机镜像。

> C++ 服务端核心源码未由上游公开，仓库保留的是 Linux 编译程序，无法从此仓库重新编译 C++ 引擎。客户端也包含发布 JS，并非完整原始 TypeScript 工程。

## 下载完整项目

### 1. 下载代码

```bash
git clone https://github.com/suyinglei66/ice-mir.git
cd ice-mir
```

也可点击 **Code → Download ZIP**，解压后进入项目根目录。源码 ZIP 本身不含 `map/`、`res/`。

### 2. 下载、校验并解压全部资源

安装更新过的 Python 3.11 或以上，在项目根目录运行：

```bash
python3 tools/download_assets.py --extract
```

Windows 可用 `py -3 tools/download_assets.py --extract`。此工具只下载、校验和解压资源，不安装或启动游戏；支持断点续传。每个分卷按 `assets-manifest.json` 校验大小和 SHA-256。

### 手动下载方式

打开 **[完整资源下载页](https://github.com/suyinglei66/ice-mir/releases/tag/v1.0-assets)**，将下面 **6 个文件全部下载**，保持名字不变，放进项目根目录的 `downloads/`：

| 文件 | 字节数 |
| --- | ---: |
| `bx-assets-20261201.tar.p000` | 503316480 |
| `bx-assets-20261201.tar.p001` | 503316480 |
| `bx-assets-20261201.tar.p002` | 503316480 |
| `bx-assets-20261201.tar.p003` | 482344960 |
| `bx-assets-20261201.tar.p01a` | 503316480 |
| `bx-assets-20261201.tar.p01b` | 399308800 |

它们是同一个 TAR 文件的连续分卷，不能只解压第一卷。下载后运行：

```bash
python3 tools/download_assets.py --directory downloads --verify-only --extract
```

最终目录应为：

```text
www/wwwroot/GameApp2/
├── index.html
├── js/
├── map/                 # 完整地图，由 Releases 补齐
├── res/                 # 角色、装备、特效等，由 Releases 补齐
├── resource/            # 界面、音频等，Git 已包含
└── resource_Publish/    # 客户端配置及发布资源，Git 已包含
```

不要多嵌套一层 `GameApp2`。音频（例如 `resource/` 下的 MP3）随 Git 仓库下载，资源分卷补齐 `map/` 和 `res/`，无需另找音频包。分卷总计约 2.90 GB；建议为下载、合并、解压和游戏运行预留至少 12 GB 空间。

## 安装运行

- **[完整安装步骤](docs/INSTALL.md)**：Debian 12 x86-64，旧版兼容库、数据库、PHP、nginx 及区服服务。
- **[AI 安装说明](AGENTS.md)**：把仓库交给 Codex 或其他 AI，要求先读该文件再安装验证。
- **[组件来源](docs/SOURCES.md)** 与 **[验证记录](docs/VALIDATION.md)**。

服务端仅支持 Linux x86-64；Windows 需要自己的 Linux VM 或 WSL2。默认示例为 Debug2 本地单区服，不接在线支付、跨服。页面标题沿用上游“复古热血封神”。

## 代码结构

```text
data/build/                     平台程序和配置
data/Debug2/                    默认单区服：DB、网关、逻辑服务
data/Debug/、data/Debug_cross/   其他区服配置和玩法文件
www/wwwroot/GameApp2/           客户端、PHP、界面、资源
www/backup/database/            干净初始化 SQL、存储过程和基础词表
tools/                         下载校验、配置兼容和组件运行工具
deploy/                        nginx、systemd 示例
docs/                          安装、来源和验证说明
```

初始化 SQL 已去除上游历史账号、角色、充值记录、邮件及活动状态；保留结构、存储过程、过滤词和必要初始计数。新部署需注册新账号，之前本机的测试角色不在仓库中。

上游整包已在本地 Debian 12 完成注册、登录、地图加载、战斗、升级及重启后存档验证。本整理版各项实际检查见验证记录，未运行的环境不声称通过。

上游未声明完整游戏的统一开源许可证；仓库公开不新增对游戏代码、美术、音频或商标的授权。商业使用或进一步分发前请核实相应权利。
