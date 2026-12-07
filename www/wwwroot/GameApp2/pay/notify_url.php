<?php
/**
赞助页面无效，用于演示！！！
**/
require_once("config.php");
require_once("lib/notify.php");
error_reporting(E_ALL^E_NOTICE^E_WARNING);
if(get_extension_funcs('mysqli')==false)
{
	exit("mysqli扩展未启用!");
}
if(!isset($_POST['sign']))
{
	$_POST = $_GET;
}

$money = floatval($_POST['money']) ;

$arr=explode("_",$_POST['name']);
$serverid = $arr['0'];
$actorid = $arr['1'];
$username = $arr['2'];
$db_name = $db[$serverid];

//计算得出通知验证结果
$alipayNotify = new AlipayNotify($alipay_config);
$verify_result = $alipayNotify->verifyNotify();

if($verify_result) {
 
$conn = new mysqli($host, $db_user, $db_passwd, $db_name,$db_port);
// 检测连接
if ($conn->connect_error) {
    die("连接失败: " . $conn->connect_error);
} 




$prodid = isset($wupin[$money]) ? $wupin[$money] : '';

$stmt = $conn->prepare("INSERT INTO `feecallback` (`pfid`, `serverid`, `actorid`, `account`, `prodid`, `num`, `oldserverid`) VALUES (?, '1', ?, ?, ?, ?, '1')");
if ($stmt === false) {
    echo "Error: " . $conn->error;
} else {
    $stmt->bind_param("sssss", $pfid, $actorid, $username, $prodid, $bili);

    if ($stmt->execute() === TRUE) {
        exit ('success');
    } else {
        echo "Error: " . $stmt->error;
    }
    $stmt->close();
}
 
$conn->close();
    
}
else {
    //验证失败
  exit("签名验证失败,一般为key id配置错误");
}

?>