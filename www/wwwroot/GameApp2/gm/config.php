<?php
error_reporting(E_ERROR | E_PARSE);
$gmcode = getenv('ICE_MIR_GM_CODE') ?: bin2hex(random_bytes(24));
require_once __DIR__ . '/../config.global.php';
$qus=array(
	'1'=>array(
		'name'=>'热血封神一区',
		'DB_HOST'=>DB_HOST,
		'DB_PORT'=>DB_PORT,
		'DB_USER'=>DB_USER,
		'DB_PSWD'=>DB_PASS,
		'DB_NAME'=>'actor_c1001'
	),
	'2'=>array(
		'name'=>'热血封神二区',
		'DB_HOST'=>DB_HOST,
		'DB_PORT'=>DB_PORT,
		'DB_USER'=>DB_USER,
		'DB_PSWD'=>DB_PASS,
		'DB_NAME'=>'actor_c1002'
	),
);
$charges=array(
	"com.game191.icelegend10" => '2W元宝',
	"com.game191.icelegend30" => '6W元宝',
	"com.game191.icelegend50" => '10W元宝',
	"com.game191.icelegend100" => '20W元宝',
	"com.game191.icelegend300" => '60W元宝',
	"com.game191.icelegend500" => '100W元宝',
	"com.game191.icelegend1000" => '200W元宝',
	"com.game191.icelegend3000" => '1000W元宝',
);
