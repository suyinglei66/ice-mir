#!/bin/bash
set -euo pipefail
ROOT="${ICE_MIR_ROOT:-/opt/ice-mir}"
legacy=0
case "${1:-}" in
    am)      base=$ROOT/data/build; binary=AMServer/amserver_r; config=AMServer/AMServerLinux.txt ;;
    back)    base=$ROOT/data/build; binary=BackStageServer/backstageserver_r; config=BackStageServer/BackStageServerLinux.txt ;;
    logger)  base=$ROOT/data/build; binary=LoggerServer/loggerserver_r; config=LoggerServer/LoggerServerLinux.txt ;;
    name)    base=$ROOT/data/build; binary=NameServer/nameserver_r; config=NameServer/NameServerLinux.txt ;;
    session) base=$ROOT/data/build; binary=SessionServer/sessionserver_r; config=SessionServer/SessionServerLinux.txt ;;
    db)      base=$ROOT/data/Debug2; binary=DBServer/dbserver_r; config=DBServer/DBServerLinux.txt; legacy=1 ;;
    gateway) base=$ROOT/data/Debug2; binary=Gateway/gateway_r; config=Gateway/GateWay.txt; legacy=1 ;;
    logic)   base=$ROOT/data/Debug2; binary=LogicServer/logicserver_r; config=LogicServer/LogicServerLinux.txt; legacy=1 ;;
    *) echo 'Usage: run-component.sh am|back|logger|name|session|db|gateway|logic' >&2; exit 1 ;;
esac
cd "$base"
exec 9< <(sleep infinity)
if [ "$legacy" = 1 ]; then
    exec /opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib "$base/$binary" "$base/$config" <&9
else
    exec "$base/$binary" "$base/$config" <&9
fi
