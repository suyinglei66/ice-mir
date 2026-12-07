<?php
/**
赞助页面无效，用于演示！！！
**/
require 'config.php';

$serverid = isset($_GET['serverId']) ? preg_replace('/[^\w]/', '', $_GET['serverId']) : '';

$roleid = isset($_GET['actorid']) ? intval($_GET['actorid']) : 0;
$money = isset($_GET['amount']) ? floatval($_GET['amount']) : 0;
$db_name = isset($db[$serverid]) ? $db[$serverid] : '';

$conn = new mysqli($host, $db_user, $db_passwd, $db_name,$db_port);
// 检测连接
if ($conn->connect_error) {
    die("连接失败: " . $conn->connect_error);
} 

$sql99 = "SELECT * FROM `actors` WHERE actorid = '{$roleid}'  limit 1";

$result = mysqli_query($conn, $sql99);
$row = mysqli_fetch_assoc($result);

$username = $row['actorname'];



$out_trade_no = date("YmdHis").mt_rand(100,999);



?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html  xmlns="http://www.w3.org/1999/xhtml">
<head>
<script src="https://apps.bdimg.com/libs/jquery/2.1.4/jquery.min.js"></script>

<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no">
<link type="text/css" rel="stylesheet" href="./img/css/style.css?<?php echo time()?>" />
	<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
	<title>赞助中心</title>
</head>
<body >
<center class="top_center" ><?php echo $yxm?></center>
<form method="post" action="api.php" role="form">

<div class="text-center">

<p class="serverlist">区服 : <?php echo htmlspecialchars($serverid)?></p>
<p class="serverlist">昵称 : <?php echo htmlspecialchars($username)?></p>
<p class="serverlist">金额 : <?php echo  $money?></p>



</div>
<div class="content">
<input type="hidden" class="game_name" id="game_name" value="<?php echo htmlspecialchars($serverid."_".$roleid."_".$username)?>"  autocomplete="off"  name="game_name"/>

<input type="hidden" name="pid" value="<?php echo $id?>" />

<input class="form-control" placeholder="商户订单号" type="hidden" value="h5<?php echo $out_trade_no ?>" name="WIDout_trade_no" type="text" readonly="readonly">

<input type="hidden" class="aaa "  autocomplete="off" value="<?php echo  $money;?>"  name="money"/>

</div>
<div class="bottom">
<p><button type="radio" value="wxpay" name="type" class="btn wxpay btn-success my-3"></button></p>
<p><button type="radio" value="alipay" name="type" class="btn alipay btn-success my-3"></button></p>
</div>
</form>
<div class="footer">
	<p ><a class="copy" href="https://嘿">网址</a></p>
	<p ><a class="url" href="https://大傻逼">支付系统</a></p>
</div>


</body>


</html>