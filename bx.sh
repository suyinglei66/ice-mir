#!/bin/bash
# ============================================================
# 冰雪传奇 H5 整包 一键启停管理脚本
# 用法:
#   ./bx.sh start   [zone]   启动平台侧 + 区服 (zone 默认 Debug2，可选 Debug / Debug_cross)
#   ./bx.sh stop    [zone]   停止区服 + 平台侧
#   ./bx.sh restart [zone]   重启
#   ./bx.sh status  [zone]   查看进程与端口状态
#   ./bx.sh logs    [zone]   跟踪区服日志 (Ctrl-C 退出)
#   ./bx.sh init-db [--force] 初始化数据库(执行 sk 建库导库)
# ============================================================

ROOT="$(cd "$(dirname "$0")" && pwd)"
ZONE="${2:-Debug2}"
BUILD_DIR="$ROOT/data/build"
ZONE_DIR="$ROOT/data/$ZONE"
PHP_CONFIG="$ROOT/www/wwwroot/GameApp2/config.global.php"

# 各区服端口（来自各区 .txt 配置，开新区后在此登记）
resolve_zone() {
case "$ZONE" in
    Debug)       GATE_PORT=9001;  LOGIC_PORT=23102; DB_PORT=32102 ;;
    Debug2)      GATE_PORT=9002;  LOGIC_PORT=23103; DB_PORT=32103 ;;
    Debug_cross) GATE_PORT="";    LOGIC_PORT=43101; DB_PORT=""     ;;
    *) echo "[错误] 未知区服目录: $ZONE (可选: Debug / Debug2 / Debug_cross)"; exit 1 ;;
esac
}

BUILD_PORTS="31000 34000 35000 5660 8500 11001"   # Session/Logger/Name/AM/BackStage/AM-HTTP

port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null && exec 3>&- && return 0 || return 1; }

proc_count() { ps aux | grep -F "$1" | grep -v grep | grep -v "/bin/bash" | wc -l; }

db_pass() { grep -oP "define\('DB_PASS',\s*'\K[^']+" "$PHP_CONFIG" 2>/dev/null || echo "123456"; }

mysql_alive() { port_open 3306; }

db_initialized() {
    local p; p=$(db_pass)
    mysql -uroot -p"$p" -N -e "SHOW DATABASES LIKE 'mmo_account';" 2>/dev/null | grep -q mmo_account
}

check_build_files() {
    for f in AMServer/amserver_r BackStageServer/backstageserver_r LoggerServer/loggerserver_r \
             NameServer/nameserver_r SessionServer/sessionserver_r; do
        [ -x "$BUILD_DIR/$f" ] || { echo "[错误] 缺少可执行文件: $BUILD_DIR/$f"; return 1; }
    done
}

check_zone_files() {
    for f in DBServer/dbserver_r Gateway/gateway_r LogicServer/logicserver_r; do
        [ -x "$ZONE_DIR/$f" ] || { echo "[错误] 缺少可执行文件: $ZONE_DIR/$f"; return 1; }
    done
}

do_start() {
    echo "=========================================="
    echo " 冰雪传奇一键启动  (区服: $ZONE)"
    echo "=========================================="

    mysql_alive || { echo "[错误] MySQL 未运行 (127.0.0.1:3306 无法连接)，请先启动 MySQL"; exit 1; }
    echo "[OK] MySQL 已在运行"

    db_initialized || { echo "[错误] 数据库未初始化，请先执行: $0 init-db"; exit 1; }

    check_build_files || exit 1
    check_zone_files || exit 1

    echo "[1/2] 启动平台侧服务 (AM/后台/日志/取名/会话)..."
    (cd "$BUILD_DIR" && setsid ./run.sh) < <(sleep infinity) >> "$BUILD_DIR/nohup.out" 2>&1
    sleep 3

    echo "[2/2] 启动区服 $ZONE (DB → Gateway → Logic)..."
    (cd "$ZONE_DIR" && setsid ./run.sh) < <(sleep infinity) >> "$ZONE_DIR/nohup.out" 2>&1
    sleep 5

    echo
    do_status
}

do_stop() {
    echo "[1/2] 停止区服 $ZONE ..."
    if [ -f "$ZONE_DIR/stop.sh" ]; then (cd "$ZONE_DIR" && ./stop.sh); fi
    echo "[2/2] 停止平台侧服务 ..."
    if [ -f "$BUILD_DIR/stop.sh" ]; then (cd "$BUILD_DIR" && ./stop.sh); fi
    pkill -x -f "sleep infinity" 2>/dev/null   # 清理启动时挂的 stdin 保持进程
    echo "已全部停止"
}

do_status() {
    echo "---------- 进程状态 ----------"
    local total=0
    for p in "AMServer/amserver_r" "BackStageServer/backstageserver_r" "LoggerServer/loggerserver_r" \
             "NameServer/nameserver_r" "SessionServer/sessionserver_r"; do
        local n; n=$(proc_count "$BUILD_DIR/$p")
        total=$((total+n))
        printf "  %-22s %s\n" "$(basename $p)" "$([ $n -gt 0 ] && echo 运行中 || echo 未运行)"
    done
    for p in "DBServer/dbserver_r" "Gateway/gateway_r" "LogicServer/logicserver_r"; do
        local n; n=$(proc_count "$ZONE_DIR/$p")
        total=$((total+n))
        printf "  %-22s %s\n" "[$ZONE] $(basename $p)" "$([ $n -gt 0 ] && echo 运行中 || echo 未运行)"
    done

    echo "---------- 端口状态 ----------"
    local fail=0
    for port in $BUILD_PORTS $GATE_PORT $LOGIC_PORT $DB_PORT; do
        [ -z "$port" ] && continue
        if port_open "$port"; then
            printf "  %-6s %s\n" "$port" "监听中"
        else
            printf "  %-6s %s\n" "$port" "未监听"
            fail=1
        fi
    done

    echo "------------------------------"
    if [ $total -gt 0 ] && [ $fail -eq 0 ]; then
        echo "[OK] 全部就绪，客户端入口: http://<本机IP>/index.html"
    elif [ $total -eq 0 ]; then
        echo "[--] 服务未启动，执行: $0 start"
    else
        echo "[警告] 部分组件未就绪，请检查各组件 log/ 目录"
    fi
}

do_logs() {
    echo "跟踪 $ZONE 日志 (Ctrl-C 退出)..."
    tail -f "$ZONE_DIR/nohup.out" "$ZONE_DIR"/Gateway/log/* "$ZONE_DIR"/DBServer/log/* 2>/dev/null
}

do_init_db() {
    mysql_alive || { echo "[错误] 请先启动 MySQL"; exit 1; }

    if [ ! -d /www/backup/database ]; then
        echo "[提示] sk 脚本写死的备份路径 /www/backup/database 不存在，尝试创建软链..."
        if sudo mkdir -p /www && sudo ln -s "$ROOT/www/backup" /www/backup 2>/dev/null; then
            echo "[OK] 已通过 sudo 创建软链"
        else
            echo "[错误] 请手动执行: sudo ln -s $ROOT/www/backup /www/backup"
            exit 1
        fi
    fi

    if db_initialized && [ "$1" != "--force" ]; then
        echo "[跳过] 数据库已初始化。如需重建请加 --force"
        echo "[警告] --force 会在已有库上重复导入 (actor_c1001 的 phpMyAdmin 备份无 DROP 语句，可能产生重复数据)"
        return 0
    fi

    echo "开始建库导库 (root@127.0.0.1，口令取自 config.global.php)..."
    (cd "$ROOT/data" && ./sk) && echo "[OK] 数据库初始化完成" || { echo "[错误] sk 执行失败，请检查上面输出"; exit 1; }
}

case "$1" in
    start)   resolve_zone; do_start ;;
    stop)    resolve_zone; do_stop ;;
    restart) resolve_zone; do_stop; sleep 2; do_start ;;
    status)  resolve_zone; do_status ;;
    logs)    resolve_zone; do_logs ;;
    init-db) shift; do_init_db "$@" ;;
    *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
