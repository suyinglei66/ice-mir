# 冰雪传奇 H5 游戏整包

传奇类 H5 MMORPG 完整部署包：Egret 5.3.10 客户端 + PHP Web 层 + C++ 游戏服务端（内嵌 Lua 脚本层）+ MySQL 数据层。

> 大体积美术资源（`map/` 2.4GB、`res/` 603MB）不在仓库内，从 [Release v1.0-assets](https://github.com/vhours/ice-mir/releases/tag/v1.0-assets) 下载全部分卷（6 个文件），合并解压到 `www/wwwroot/GameApp2/` 下：
>
> ```bash
> cat bx-assets-20261201.tar.p* > bx-assets-20261201.tar
> tar xf bx-assets-20261201.tar -C www/wwwroot/GameApp2/
> ```

## 目录结构

```
bx.sh                  一键管理脚本（start/stop/restart/status/logs/init-db）
data/
  build/               平台侧服务（AM 账号充值 / 后台 / 日志 / 取名 / 会话）
  Debug2/              区服实例（DB → Gateway → Logic 三件套 + Lua 脚本层）
  Debug/ Debug_cross/  多区与跨服实例副本
  sk                   数据库初始化脚本（建 9 库并导入备份）
  add_indexes.sql      补充索引（幂等，sk 末尾自动执行）
www/
  wwwroot/GameApp2/    Web 站点根（客户端 + login/pay/gm PHP + resource_Publish）
  backup/database/     MySQL 安装备份（8 个 dump）
```

## 部署

1. Linux x86-64 + MySQL(MariaDB) + PHP(mysqli) + nginx，站点根指向 `www/wwwroot/GameApp2`
2. 数据库口令与站点 IP 统一配置在 `www/wwwroot/GameApp2/config.global.php`（服务端 `data/*/DBServer/*.txt` 需同步）
3. `./bx.sh init-db` 建库导库
4. `./bx.sh start` 启动平台侧 + 区服（守护进程自动拉活）
5. 浏览器访问入口页注册登录；区服网关端口见 `GetServerList.php`

## 运行时说明

- 区服二进制经 strip 去除调试符号；`log/`、`runtime/` 由服务进程自动重建
- 平台侧五件套走宿主运行时；区服三件套通过 `ld-2.19.so` 引导旧版 glibc/libstdc++ 运行
