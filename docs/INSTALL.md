# Linux 安装与验证

以下命令面向 **专用的新 Debian 12 x86-64 虚拟机**，按顺序执行。已存在的 MySQL、nginx 或业务数据不能直接按此覆盖。建议 4 GB 内存、12 GB 以上可用磁盘。Windows 用户先准备可用 Linux VM 或 WSL2；浏览器在 Windows 时需转发网页端口与 9002 网关端口。

## 1. 代码、资源、依赖

以能使用 sudo 的用户登录。后面的系统配置命令在 `sudo -i` 的 root shell 内执行。

```bash
sudo -i
apt-get update
apt-get install -y git curl ca-certificates python3 nginx mariadb-server php-fpm php-mysql binutils
git clone https://github.com/suyinglei66/ice-mir.git /opt/ice-mir
cd /opt/ice-mir
python3 tools/download_assets.py --extract
chmod -R a+rX www/wwwroot/GameApp2/map www/wwwroot/GameApp2/res
timedatectl set-timezone Asia/Shanghai
```

下载受阻时，先用浏览器从 [Releases](https://github.com/suyinglei66/ice-mir/releases/tag/v1.0-assets) 获取全部六卷，放进 `/opt/ice-mir/downloads/`，运行：

```bash
python3 tools/download_assets.py --verify-only --extract
```

没有可用 Python TAR 过滤支持时，在六卷校验通过后，也可以合并、解压：

```bash
cat downloads/bx-assets-20261201.tar.p000 downloads/bx-assets-20261201.tar.p001 downloads/bx-assets-20261201.tar.p002 downloads/bx-assets-20261201.tar.p003 downloads/bx-assets-20261201.tar.p01a downloads/bx-assets-20261201.tar.p01b > downloads/bx-assets-20261201.tar
tar --no-same-owner --no-same-permissions -xf downloads/bx-assets-20261201.tar -C www/wwwroot/GameApp2
chmod -R a+rX www/wwwroot/GameApp2/map www/wwwroot/GameApp2/res
```

## 2. 独立旧版兼容库

原服务端依赖 `libmysqlclient.so.16`，区服程序需旧版加载器。只解压，不用 `dpkg -i` 安装旧 libc 到系统。

```bash
mkdir -p /opt/legacy-downloads /opt/legacy-root /opt/legacy-libs
cd /opt/legacy-downloads
curl --fail --location --retry 5 --output libc6.deb 'https://archive.debian.org/debian/pool/main/g/glibc/libc6_2.19-18+deb8u10_amd64.deb'
curl --fail --location --retry 5 --output libgcc1.deb 'https://archive.debian.org/debian/pool/main/g/gcc-4.9/libgcc1_4.9.2-10+deb8u1_amd64.deb'
curl --fail --location --retry 5 --output libstdc++.deb 'https://archive.debian.org/debian/pool/main/g/gcc-4.9/libstdc++6_4.9.2-10+deb8u1_amd64.deb'
curl --fail --location --retry 5 --output libmysqlclient16.deb 'https://archive.debian.org/debian/pool/main/m/mysql-5.1/libmysqlclient16_5.1.73-1+deb6u1_amd64.deb'
for package in *.deb; do dpkg-deb -x "$package" /opt/legacy-root; done
cp -a /opt/legacy-root/lib/x86_64-linux-gnu/. /opt/legacy-libs/
cp -a /opt/legacy-root/usr/lib/x86_64-linux-gnu/. /opt/legacy-libs/
find /opt/legacy-root/usr/lib -maxdepth 1 -name 'libmysqlclient*' -exec cp -a '{}' /opt/legacy-libs/ \;
cp -a /opt/legacy-libs/libmysqlclient*.so* /usr/local/lib/
ldconfig
cd /opt/ice-mir
find data -type f -name '*_r' -exec chmod +x '{}' +
find data -type f -name '*.sh' -exec chmod +x '{}' +
chmod +x data/sk tools/run-component.sh
/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib --list data/Debug2/LogicServer/logicserver_r
```

最后一条不应出现 `not found`。`libz.so.1` 由系统包提供，平台服务用系统运行时及旧 MySQL 客户端库。

## 3. 初始化干净数据库

原配置使用本地演示密码 `root / 123456`。示例仅用于隔离的本地体验环境，数据库不向外暴露。要换密码，需同步 `config.global.php`、`data/sk` 及所有服务配置的数据库密码字段。

先创建兼容设置。若指定文件已存在，先检查其内容再操作：

```bash
cat >/etc/mysql/mariadb.conf.d/99-ice-mir.cnf <<'EOF'
[mysqld]
bind-address=127.0.0.1
sql_mode=NO_ENGINE_SUBSTITUTION
character-set-server=utf8
collation-server=utf8_general_ci
EOF
systemctl enable --now mariadb
systemctl restart mariadb
mysql -uroot <<'SQL'
ALTER USER 'root'@'localhost' IDENTIFIED BY '123456';
CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '123456';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL
```

仅在首次新库初始化时运行以下命令。若 `SHOW DATABASES` 中已有本项目库，先核对，不能重复导入或强制重建。

```bash
mysql -uroot -p123456 -N -e 'SHOW DATABASES;'
mkdir -p /www
ln -s /opt/ice-mir/www/backup /www/backup
cd /opt/ice-mir
bash bx.sh init-db
```

`/www/backup` 已存在时先检查，不能覆盖其他项目。应创建 9 个库：`actor_c1001`、`actor_c1002`、`actor_cross1`、`log_s1`、`mmo_account`、`web`、`zgame_amdb`、`zgame_command`、`zgame_name`。

检查导入输出有无 ERROR，再查表数量、存储过程和空历史数据：

```bash
mysql -uroot -p123456 -e "SELECT TABLE_SCHEMA,COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA IN ('actor_c1001','actor_c1002','actor_cross1','log_s1','mmo_account','web','zgame_amdb','zgame_command','zgame_name') GROUP BY TABLE_SCHEMA;"
mysql -uroot -p123456 -e "SELECT ROUTINE_SCHEMA,COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA IN ('actor_c1001','actor_c1002','actor_cross1','mmo_account','zgame_name') GROUP BY ROUTINE_SCHEMA;"
mysql -uroot -p123456 -e 'SELECT COUNT(*) FROM web.user; SELECT COUNT(*) FROM actor_c1002.actors; SELECT COUNT(*) FROM mmo_account.globaluser;'
```

最后三项在新部署、未注册前应为 0。

## 4. 本地区服与 PHP/nginx

```bash
cd /opt/ice-mir
python3 tools/configure_local.py --site-host 127.0.0.1
php -l www/wwwroot/GameApp2/config.global.php
```

这个工具仅将 Debug2 展示为本地体验服，设置站点主机、将旧跨服指向本机，首次替换旧开服日期，并补齐客户端缺失的活动 10274 定义。已经替换过的开服日期不会再次重置。

若浏览器在宿主 Windows，必须让 `--site-host` 指向浏览器能访问的游戏网关主机；例如 VM 做了 `127.0.0.1:9002 → VM:9002` 转发时仍填 `127.0.0.1`。网页和网关是两个端口，不能只转发网页。

```bash
cp deploy/nginx.conf /etc/nginx/sites-available/ice-mir
ln -s /etc/nginx/sites-available/ice-mir /etc/nginx/sites-enabled/ice-mir
nginx -t
systemctl enable --now php8.2-fpm nginx
systemctl reload nginx
```

示例监听 `127.0.0.1:8080`，不改已有 default 站点；如需 VM 转发或局域网访问，再将监听地址改成指定网卡 IP 或 `0.0.0.0:8080`，并配置相应访问范围。默认禁用 `/gm/`、`/pay/`，不影响注册登录和本地玩法。

## 5. 服务管理

使用 systemd 示例；不要再执行 `bx.sh start` 或旧 `run.sh` 同时启动同一批程序。

```bash
mkdir -p /opt/ice-mir/local-logs
cp deploy/ice-mir@.service /etc/systemd/system/
systemctl daemon-reload
for component in am back logger name session; do systemctl enable --now "ice-mir@$component.service"; done
for component in db gateway logic; do systemctl enable --now "ice-mir@$component.service"; done
systemctl --no-pager --plain list-units 'ice-mir@*'
ss -lntp
```

应看到 8 个组件正常运行；10 个内部端口为 3306、31000、34000、35000、5660、8500、11001、32103、23103、9002。首次初始化可能较慢，检查进程是否反复退出。

```bash
tail -n 60 /opt/ice-mir/local-logs/logic.log
tail -n 60 /opt/ice-mir/local-logs/db.log
curl --fail http://127.0.0.1:8080/GetServerList.php
```

跨服与独立 LocalLogServer 未部署时可能有对应连接失败日志，这是当前单区部署范围；不要改回上游旧公网 IP，也不要称已完成跨服验证。

## 6. 浏览器实测

打开 `http://127.0.0.1:8080/`，会进入登录/注册页。输入自己的新账号、密码并提交，选择本地体验服，进入游戏。初次游戏资源加载较慢。

检查地图、人物和怪物正常显示，WebSocket 连接 9002，尝试移动、战斗或跟随新手任务。浏览器控制台不应有资源 403/404；如果 403，检查资源可读权限及 nginx 日志。

正常关闭浏览器并停止服务，再重启，确认角色进度恢复：

```bash
for component in logic gateway db session name logger back am; do systemctl stop "ice-mir@$component.service"; done
for component in am back logger name session db gateway logic; do systemctl start "ice-mir@$component.service"; done
```

不要强制 kill 数据服务或在写库时复制存档。已有存档维护使用数据库备份；恢复操作需要单独核对目标库。
