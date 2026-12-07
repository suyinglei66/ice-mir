#!/bin/bash
cd $(cd "$(dirname "$0")" && pwd)
path=`pwd`
./stop.sh

echo "======================【启动】========================"
if [ "$2" == "Debug2" ]; then
        dm='_d'
else
        dm='_r'
fi

datetime=`date "+%Y-%m-%d.%H:%M:%S"`

echo "["$datetime"] 正在启动 DB 服务器 [dbserver$dm]..."
/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/DBServer/dbserver$dm $path/DBServer/DBServerLinux.txt <&0 > /dev/null &
echo "执行命令：$path/DBServer/dbserver$dm $path/DBServer/DBServerLinux.txt"

echo "["$datetime"] 正在启动 Gateway 服务器 [gateway$dm]..."
/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/Gateway/gateway$dm $path/Gateway/GateWay.txt <&0 > /dev/null &
echo "执行命令：$path/Gateway/gateway$dm $path/Gateway/GateWay.txt"

echo "["$datetime"] 正在启动 Logic 服务器 [logicserver$dm]..."
/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/LogicServer/logicserver$dm $path/LogicServer/LogicServerLinux.txt <&0 > /dev/null &
echo "执行命令：$path/LogicServer/logicserver$dm $path/LogicServer/LogicServerLinux.txt"

echo "["$datetime"] 正在启动 守护进程..."
nohup $path/daemon.sh "$dm" "$path" <&0 &
echo $datetime" 服务器启用完成!"
