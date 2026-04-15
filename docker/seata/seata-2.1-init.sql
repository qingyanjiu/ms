-- Seata 2.1.0 Server 端建表语句
-- 使用前先创建数据库: CREATE DATABASE IF NOT EXISTS `ry-seata` DEFAULT CHARACTER SET utf8mb4;

USE `ry-seata`;

-- Global Session 表 - 存储全局事务信息
CREATE TABLE IF NOT EXISTS `global_table`
(
    `xid`                       VARCHAR(128) NOT NULL,
    `transaction_id`             BIGINT,
    `status`                    TINYINT      NOT NULL,
    `application_id`            VARCHAR(32),
    `transaction_service_group`  VARCHAR(32),
    `transaction_name`           VARCHAR(128),
    `timeout`                   INT,
    `begin_time`                BIGINT,
    `application_data`          VARCHAR(2000),
    `gmt_create`                DATETIME,
    `gmt_modified`              DATETIME,
    PRIMARY KEY (`xid`),
    KEY `idx_status_gmt_modified` (`status`, `gmt_modified`),
    KEY `idx_transaction_id` (`transaction_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Branch Session 表 - 存储分支事务信息
CREATE TABLE IF NOT EXISTS `branch_table`
(
    `branch_id`         BIGINT       NOT NULL,
    `xid`               VARCHAR(128) NOT NULL,
    `transaction_id`    BIGINT,
    `resource_group_id` VARCHAR(32),
    `resource_id`       VARCHAR(256),
    `branch_type`       VARCHAR(8),
    `status`            TINYINT,
    `client_id`         VARCHAR(64),
    `application_data`  VARCHAR(2000),
    `gmt_create`        DATETIME(6),
    `gmt_modified`      DATETIME(6),
    PRIMARY KEY (`branch_id`),
    KEY `idx_xid` (`xid`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Lock 表 - 存储分布式锁信息
CREATE TABLE IF NOT EXISTS `lock_table`
(
    `row_key`         VARCHAR(128) NOT NULL,
    `xid`             VARCHAR(96),
    `transaction_id`  BIGINT,
    `branch_id`       BIGINT       NOT NULL,
    `resource_id`     VARCHAR(256),
    `table_name`      VARCHAR(32),
    `pk`              VARCHAR(36),
    `status`          TINYINT      NOT NULL DEFAULT 0 COMMENT '0:locked,1:unlock',
    `gmt_create`      DATETIME,
    `gmt_modified`    DATETIME,
    PRIMARY KEY (`row_key`),
    KEY `idx_branch_id` (`branch_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- 分布式锁表 (Seata 1.8+)
CREATE TABLE IF NOT EXISTS `distributed_lock` (
    `lock_key` char(20) NOT NULL,
    `lock_value` varchar(20) NOT NULL,
    `expire` bigint(20),
    PRIMARY KEY (`lock_key`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO distributed_lock VALUES ('AsyncCommitting','',0);
INSERT INTO distributed_lock VALUES ('RetryCommitting','',0);
INSERT INTO distributed_lock VALUES ('RetryRollbacking','',0);
INSERT INTO distributed_lock VALUES ('TxTimeoutCheck','',0);

-- 控制表 (Seata 1.8+)
CREATE TABLE IF NOT EXISTS `control_table`
(
    `id`             BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `tree_name`     VARCHAR(64)  NOT NULL,
    `node_name`     VARCHAR(64)  NOT NULL,
    `type`          INT          NOT NULL,
    `status`        INT          NOT NULL DEFAULT 1,
    `gmt_create`    DATETIME(3)  NOT NULL,
    `gmt_modified`  DATETIME(3)  NOT NULL,
    UNIQUE KEY `uk_tree_node` (`tree_name`, `node_name`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ============================================
-- 以下表需要在业务数据库中创建，不是 Seata Server 端
-- ============================================

-- AT 模式 undo_log 表 - 必须创建在你自己的业务数据库中
-- 注意: 这个表不是创建在 seata 数据库，而是你的业务数据库 (如 ry-cloud)
CREATE TABLE IF NOT EXISTS `undo_log`
(
    `branch_id`     BIGINT(20)   NOT NULL COMMENT 'branch transaction id',
    `xid`           VARCHAR(100) NOT NULL COMMENT 'global transaction id',
    `context`       VARCHAR(128) NOT NULL COMMENT 'undo_log context,such as serialization',
    `rollback_info` LONGBLOB     NOT NULL COMMENT 'rollback info',
    `log_status`    INT(11)      NOT NULL COMMENT '0:normal status,1:defense status',
    `log_created`   DATETIME(6)  NOT NULL COMMENT 'create datetime',
    `log_modified`   DATETIME(6)  NOT NULL COMMENT 'modify datetime',
    UNIQUE KEY `ux_undo_log` (`xid`, `branch_id`)
) ENGINE = InnoDB AUTO_INCREMENT = 1 DEFAULT CHARSET = utf8mb4 COMMENT ='AT transaction mode undo table';
