# AI 安装与维护说明

先读 `README.md`、`docs/INSTALL.md`、`docs/SOURCES.md`，再将完整游戏部署到用户指定的 Linux 环境。

## 边界

- 没有 C++ 核心源码，不能声称编译引擎；保留的是上游原程序。
- 不需要一键启动 EXE、个人存档或虚拟机镜像。
- `assets-manifest.json` 是资源名称、大小、SHA-256 和下载地址的唯一清单；6 卷缺一不可。
- 不提交密钥、令牌、账号/角色数据、运行日志、下载包和资源解压产物。

## 安装顺序

1. 检查 OS、架构、内存、磁盘和端口。已验证基础环境为 Debian 12 x86-64、PHP 8.2、MariaDB 10.11；Windows 需 Linux VM 或 WSL2。
2. 按用户授权部署；示例为专用的新 Linux VM。已有数据库/nginx 时先核对冲突，不能覆盖已有应用或数据。
3. 下载 Git 代码，执行 `python3 tools/download_assets.py --extract`，检查六卷哈希和最终目录。网络失败保留 `.part` 断点，不关闭 TLS 校验或改用未知镜像。
4. 按 `docs/INSTALL.md` 安装系统依赖、旧版 libc/libstdc++/libgcc/libmysqlclient。旧库独立解压，不替换系统 libc。
5. 初始化干净数据库，保留存储过程。若库已有内容，停止初始化并核对，不使用 `--force` 重建。
6. 执行 `tools/configure_local.py`，修复单区地址和客户端活动 10274。工具可重复运行，不重置已运行区服开服时间。
7. 部署 `deploy/` 示例，先平台服务再区服。不要同时用 `bx.sh` 守护进程和 systemd 管理相同程序。
8. 实测注册、登录、网关 WebSocket、场景与地图显示、移动或战斗，正常关机后检查存档恢复。

## 验证标准

- 六卷大小和 SHA-256 正确，`map/`、`res/` 落在 `www/wwwroot/GameApp2/`，nginx 能读取。
- 9 个库已导入，存储过程存在，历史账号/角色为空；SQL 出错不可忽略。
- `am/back/logger/name/session/db/gateway/logic` 8 个组件运行稳定，不能处于重启循环。
- 端口：3306、31000、34000、35000、5660、8500、11001、32103、23103、9002。
- `GetServerList.php` 返回 Debug2，注册成功，浏览器连接 `ws://<站点主机>:9002/`。
- 语法检查、端口监听不能代替进入游戏实测；交付时分别报告静态检查、实际效果和限制。

## 排障

- 地图 403：使用 `chmod -R a+rX map res`，不要 `chmod 777`。
- 缺 `libmysqlclient.so.16`：检查 `/usr/local/lib`、`ldconfig`；逻辑区服还需 `/opt/legacy-libs/ld-2.19.so`。
- 活动 10274 错误：检查配置工具和客户端配置包，不隐藏弹窗掩盖错误。
- 跨服或 LocalLogServer 未部署：记录单区限制；不要连接上游遗留公网地址。
- 修改后检查整个任务差异，清理本次废弃实现，保留用户原有文件和数据。
