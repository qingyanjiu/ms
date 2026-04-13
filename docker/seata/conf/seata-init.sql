-- Seata 数据库初始化脚本
-- 创建 seata 数据库
CREATE DATABASE IF NOT EXISTS seata DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE seata;

-- 全局表（表锁）
CREATE TABLE IF NOT EXISTS `global_table` (
  `xid` varchar(128) NOT NULL,
  `transaction_id` bigint DEFAULT NULL,
  `status` tinyint NOT NULL COMMENT 'TransactionStatus:Started,Committing,Committed,Rollbacking,Rollbacked,TimeoutRollbacking,TimeoutRollbacked,AsyncCommitting',
  `application_id` varchar(64) DEFAULT NULL,
  `transaction_service_group` varchar(64) DEFAULT NULL,
  `transaction_name` varchar(64) DEFAULT NULL,
  `timeout` int DEFAULT NULL,
  `begin_time` bigint DEFAULT NULL,
  `application_data` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`xid`),
  KEY `idx_gid_transaction_id` (`transaction_id`),
  KEY `idx_status_transaction_id` (`status`,`transaction_id`),
  KEY `idx_begin_time` (`begin_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 分支会话表
CREATE TABLE IF NOT EXISTS `branch_table` (
  `branch_id` bigint NOT NULL,
  `xid` varchar(128) NOT NULL,
  `transaction_id` bigint DEFAULT NULL,
  `resource_group_id` varchar(32) DEFAULT NULL,
  `resource_id` varchar(256) DEFAULT NULL,
  `branch_type` varchar(8) DEFAULT NULL,
  `status` tinyint DEFAULT NULL,
  `client_id` varchar(64) DEFAULT NULL,
  `application_data` varchar(2000) DEFAULT NULL,
  PRIMARY KEY (`branch_id`),
  KEY `idx_xid` (`xid`),
  KEY `idx_transaction_id` (`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 分布式锁表
CREATE TABLE IF NOT EXISTS `lock_table` (
  `row_key` varchar(128) NOT NULL,
  `xid` varchar(128) DEFAULT NULL,
  `transaction_id` bigint DEFAULT NULL,
  `branch_id` bigint NOT NULL,
  `resource_id` varchar(256) DEFAULT NULL,
  `table_name` varchar(32) DEFAULT NULL,
  `pk` varchar(36) DEFAULT NULL,
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '0:locked ,1:rollbacking',
  PRIMARY KEY (`row_key`),
  KEY `idx_xid` (`xid`),
  KEY `idx_branch_id` (`branch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- undo_log 表（AT 模式必需）
CREATE TABLE IF NOT EXISTS `undo_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `branch_id` bigint NOT NULL,
  `xid` varchar(100) NOT NULL,
  `context` varchar(128) NOT NULL,
  `rollback_info` longtext NOT NULL,
  `log_status` int NOT NULL,
  `log_created` datetime NOT NULL,
  `log_modified` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ux_undo_log` (`xid`,`branch_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 以下表在 Seata Server 1.8.0+ 版本中使用
-- ============================================

-- 事务组会话表
CREATE TABLE IF NOT EXISTS `distributed_table` (
  `id` bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `xid` varchar(128) NOT NULL,
  `transaction_id` bigint DEFAULT NULL,
  `status` tinyint DEFAULT NULL,
  `application_id` varchar(64) DEFAULT NULL,
  `transaction_service_group` varchar(64) DEFAULT NULL,
  `transaction_name` varchar(64) DEFAULT NULL,
  `timeout` int DEFAULT NULL,
  `begin_time` bigint DEFAULT NULL,
  `application_data` varchar(2000) DEFAULT NULL,
  UNIQUE KEY `ux_distributed_xid` (`xid`),
  KEY `idx_gid_transaction_id` (`transaction_id`),
  KEY `idx_status_transaction_id` (`status`,`transaction_id`),
  KEY `idx_begin_time` (`begin_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 控制表
CREATE TABLE IF NOT EXISTS `control_table` (
  `id` bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `tree_name` varchar(64) NOT NULL,
  `node_name` varchar(64) NOT NULL,
  `type` int NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `gmt_modified` datetime NOT NULL,
  `gmt_created` datetime NOT NULL,
  UNIQUE KEY `uk_tree_node` (`tree_name`,`node_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
