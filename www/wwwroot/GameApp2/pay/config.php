<?php
/**
赞助页面无效，用于演示！！！
**/


//↓↓↓↓↓↓↓↓↓↓请在这里配置您的基本信息↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓

$id = getenv('ICE_MIR_PAY_ID') ?: '';	
//商户id  110 获取

$apikey = getenv('ICE_MIR_PAY_KEY') ?: '';	
//商户密钥  100 获取

 require_once __DIR__ . '/../config.global.php';
 $host = DB_HOST;//本地连接数据库
 $db_user = DB_USER;//数据库用户名
 $db_passwd = DB_PASS;//数据库密码
 $db_port = DB_PORT;//数据库端口

$yxm ="雪儿传奇";	
//你的游戏名字
$bili = "1"; // 写2 就是双倍领取! 卷死他们

//↑↑↑↑↑↑↑↑↑↑请在这里配置您的基本信息↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑


$pfid = '10003';//因版本而异. 最好对接好后测试一下每一笔充值
$db = array(
    "s1"=>"actor_c1001", //一区角色所在数据库
	"s2"=>"actor_c1002", //二区
);

 $wupin = array(
    "10"=>"com.game191.icelegend10", 
	"30"=>"com.game191.icelegend30", 
	"50"=>"com.game191.icelegend50", 
	"100"=>"com.game191.icelegend100", 
	"300"=>"com.game191.icelegend300", 
	"500"=>"com.game191.icelegend500", 
	"1000"=>"com.game191.icelegend1000", 
	"3000"=>"com.game191.icelegend3000", 
);

//↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓以下内容不懂技术不要修改↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓




$alipay_config['partner']		= $id ;
$alipay_config['key']			= $apikey;
//签名方式 不需修改
$alipay_config['sign_type']    = strtoupper('MD5');

//字符编码格式 目前支持 gbk 或 utf-8
$alipay_config['input_charset']= strtolower('utf-8');

//访问模式,根据自己的服务器是否支持ssl访问，若支持请选择https；若不支持请选择http
$alipay_config['transport']    = 'http';
date_default_timezone_set("PRC");
$alipay_config['apiurl']    = 'https://不知道/';
?>