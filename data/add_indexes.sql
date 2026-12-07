-- 游戏数据库补充索引（幂等，可重复执行）
-- 用法: mysql -uroot -p < add_indexes.sql   （sk 建库后自动执行）
-- 说明: feecallback 的发货轮询按 flag+actorid 过滤，actors 的 GM 查询按 actorname 过滤，
--       原始备份均无这两类二级索引，数据量增长后会退化为全表扫描。

USE `actor_c1001`;
ALTER TABLE `feecallback` ADD INDEX IF NOT EXISTS `idx_flag_actor` (`flag`, `actorid`);
ALTER TABLE `actors`     ADD INDEX IF NOT EXISTS `idx_actorname` (`actorname`);

USE `actor_c1002`;
ALTER TABLE `feecallback` ADD INDEX IF NOT EXISTS `idx_flag_actor` (`flag`, `actorid`);
ALTER TABLE `actors`     ADD INDEX IF NOT EXISTS `idx_actorname` (`actorname`);

USE `actor_cross1`;
ALTER TABLE `feecallback` ADD INDEX IF NOT EXISTS `idx_flag_actor` (`flag`, `actorid`);
ALTER TABLE `actors`     ADD INDEX IF NOT EXISTS `idx_actorname` (`actorname`);
