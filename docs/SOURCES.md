# 来源与整理范围

上游游戏：[vhours/ice-mir](https://github.com/vhours/ice-mir)。原资源：[v1.0-assets](https://github.com/vhours/ice-mir/releases/tag/v1.0-assets)。本次基于 2026-12-04 下载的 main 分支 ZIP，原说明保留为 `README.upstream.md`。

完整资源按上游原始 6 卷上传至本仓库 Releases，内容不改，SHA-256 见 `assets-manifest.json`。音频和其他较小资源保留在 Git 代码目录。服务端只有 Linux 原程序，没有 C++ 核心源码；客户端为发布文件和部分源码。

## 整理内容

- 上传 Lua、PHP、JS/TS、EXML、配置、基础 SQL 和运行所需的服务端程序。
- 去掉历史数据、日志、原调试二进制及无关本机产物。SQL 清理仅去掉顶层历史 INSERT，保留 DELIMITER 区域中的存储过程和必要基础词表、计数。
- 旧支付/GM 密钥改为环境变量；默认 nginx 禁用 `/gm/`、`/pay/`。
- 增加文档、下载校验、配置兼容补丁、组件运行脚本和部署示例。没有上传 Windows 一键运行、自解压或分片合并程序。

## 运行依赖与授权

系统包来自 Debian 官方仓库；旧版兼容库来自 https://archive.debian.org/debian/pool/ ，只解压到独立目录。许可保留在各 `.deb` 的 `usr/share/doc/`。QEMU 不在此仓库分发，Windows 用户自行选择 Linux 环境。

上游未声明完整游戏的统一开源许可证。本次整理不新增对原代码、美术、音频、商标的授权，不把其他项目的 MIT/GPL 套用到整个游戏。保留上游注释和来源，商业使用或进一步分发前须核实权利。
