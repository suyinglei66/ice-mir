<?php
// 区服列表 API：srvaddr/srvport 由 config.global.php 统一配置，换服务器 IP 只改那一处
require_once __DIR__ . '/config.global.php';

header('Content-Type: application/json; charset=utf-8');

$servers = array(
    array('id' => '4', 'serverName' => '手游源码网一区', 'srvaddr' => SITE_IP, 'srvport' => '9001',
          'srvid' => '1', 'type' => '1', 'opentime' => '2022-02-10 12:00:00', 'pf' => 'dudu',
          'serverAlias' => 's1', 'originalSrvid' => '1', 'isForbidRegister' => '0'),
    array('id' => '4', 'serverName' => '手游源码网二区', 'srvaddr' => SITE_IP, 'srvport' => '9002',
          'srvid' => '2', 'type' => '1', 'opentime' => '2022-02-10 12:00:00', 'pf' => 'dudu',
          'serverAlias' => 's2', 'originalSrvid' => '1', 'isForbidRegister' => '0'),
);

echo json_encode(array(
    'login' => array(),
    'serverlist' => array(array(
        'name' => '1-200区',
        'serverlist' => $servers,
    )),
), JSON_UNESCAPED_UNICODE);
