#!/bin/bash
if [ -n "$1" ]; then
    dm=$1
else
    dm='_r'
fi

if [ -n "$2" ]; then
    path=$2
else
    path=`pwd`
fi

# 自持保活管道：daemon 持有写端 fd9，重启的子进程以 <&9 继承永不 EOF 的 stdin
exec 9< <(sleep infinity)

while true;
do
	echo "Begin Check"
	sleep 10

	ret=`ps x |grep $path/DBServer/dbserver$dm|grep -v grep|grep -v "/bin/bash"|wc -l`
	if [ $ret == 0 ];
	then
		/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/DBServer/dbserver$dm $path/DBServer/DBServerLinux.txt <&9 > /dev/null &
		echo "$path/DBServer/dbserver$dm $path/DBServer/DBServerLinux.txt"
	fi

	ret=`ps x |grep $path/Gateway/gateway$dm|grep -v grep|grep -v "/bin/bash"|wc -l`
	if [ $ret == 0 ];
	then
		/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/Gateway/gateway$dm $path/Gateway/GateWay.txt <&9 > /dev/null &
		echo "$path/Gateway/gateway$dm $path/Gateway/GateWay.txt"
	fi

	ret=`ps x |grep $path/LogicServer/logicserver$dm|grep -v grep|grep -v "/bin/bash"|wc -l`
	if [ $ret == 0 ];
	then
		/opt/legacy-libs/ld-2.19.so --library-path /opt/legacy-libs:/usr/local/lib $path/LogicServer/logicserver$dm $path/LogicServer/LogicServerLinux.txt <&9 > /dev/null &
		echo "$path/LogicServer/logicserver$dm $path/LogicServer/LogicServerLinux.txt"
	fi

done
