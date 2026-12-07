<?php
/**
 * 全局集中配置 —— 本项目 PHP 侧（login / pay / gm / microclient / GetServerList）
 * 数据库与站点参数的唯一入口，改这里即可全站生效。
 * 注意：游戏服务端 data 目录下各区服的 DBServer 配置（.txt）是独立一份，需手动同步修改。
 */
define('DB_HOST', '127.0.0.1');
define('DB_PORT', 3306);
define('DB_USER', 'root');
define('DB_PASS', '123456');            // 上线前务必更换强口令，并同步修改 DBServer 配置
define('SITE_IP', '127.0.0.1');    // 部署机公网 IP（GetServerList.php 使用），换机/上线时改这里
