-- Seata 业务表建表语句
-- 用于演示 AT、TCC、XA、Saga 四种分布式事务模式
-- 创建在业务数据库中（如 ry-cloud）

-- ============================================
-- AT 模式必须表：undo_log
-- Seata AT 模式使用 undo_log 记录数据快照实现自动回滚
-- ============================================
CREATE TABLE IF NOT EXISTS `undo_log`
(
    `branch_id`     BIGINT(20)   NOT NULL COMMENT 'branch transaction id',
    `xid`           VARCHAR(100) NOT NULL COMMENT 'global transaction id',
    `context`       VARCHAR(128) NOT NULL COMMENT 'undo_log context,such as serialization',
    `rollback_info` LONGBLOB     NOT NULL COMMENT 'rollback info',
    `log_status`    INT(11)      NOT NULL COMMENT '0:normal status,1:defense status',
    `log_created`   DATETIME(6)  NOT NULL COMMENT 'create datetime',
    `log_modified`  DATETIME(6)  NOT NULL COMMENT 'modify datetime',
    UNIQUE KEY `ux_undo_log` (`xid`, `branch_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT ='AT transaction mode undo table';

-- ============================================
-- 账户表：演示转账、扣款等场景
-- ============================================
CREATE TABLE IF NOT EXISTS `seata_account`
(
    `id`            BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `user_id`       VARCHAR(64)  NOT NULL COMMENT '用户ID',
    `balance`       DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '账户余额',
    `frozen_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '冻结金额（TCC模式使用）',
    `gmt_create`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `gmt_modified`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT ='账户表';

-- 初始化测试数据
INSERT INTO `seata_account` (`user_id`, `balance`, `frozen_amount`) VALUES
    ('user001', 10000.00, 0.00),
    ('user002', 10000.00, 0.00),
    ('user003', 5000.00, 0.00)
ON DUPLICATE KEY UPDATE `balance` = VALUES(`balance`);

-- ============================================
-- 库存表：演示扣库存场景
-- ============================================
CREATE TABLE IF NOT EXISTS `seata_storage`
(
    `id`            BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `product_code`  VARCHAR(64)  NOT NULL COMMENT '商品编码',
    `product_name`  VARCHAR(128)          DEFAULT NULL COMMENT '商品名称',
    `total`         INT          NOT NULL DEFAULT 0 COMMENT '总库存',
    `used`          INT          NOT NULL DEFAULT 0 COMMENT '已用库存',
    `frozen`        INT          NOT NULL DEFAULT 0 COMMENT '冻结库存（TCC模式使用）',
    `gmt_create`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `gmt_modified`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    UNIQUE KEY `uk_product_code` (`product_code`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT ='库存表';

INSERT INTO `seata_storage` (`product_code`, `product_name`, `total`, `used`, `frozen`) VALUES
    ('P001', 'iPhone 15', 100, 0, 0),
    ('P002', 'MacBook Pro', 50, 0, 0),
    ('P003', 'AirPods Pro', 200, 0, 0)
ON DUPLICATE KEY UPDATE `total` = VALUES(`total`);

-- ============================================
-- 订单表：演示下单场景
-- ============================================
CREATE TABLE IF NOT EXISTS `seata_order`
(
    `id`            BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `order_no`      VARCHAR(64)  NOT NULL COMMENT '订单号',
    `user_id`       VARCHAR(64)  NOT NULL COMMENT '用户ID',
    `product_code`  VARCHAR(64)  NOT NULL COMMENT '商品编码',
    `count`         INT          NOT NULL DEFAULT 1 COMMENT '购买数量',
    `unit_price`    DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '单价',
    `total_amount`  DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '订单总金额',
    `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '订单状态：0-创建 1-已支付 2-已取消 3-已完成',
    `gmt_create`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `gmt_modified`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    KEY `idx_user_id` (`user_id`),
    KEY `idx_order_no` (`order_no`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT ='订单表';

-- ============================================
-- 分布式锁表：Seata Server 端表（已在 seata-2.1-init.sql 中创建）
-- 此处仅作记录，无需再次创建
-- ============================================
-- 需在 ry-seata 数据库中执行以下表（见 seata-2.1-init.sql）：
--   global_table      - 全局事务表
--   branch_table      - 分支事务表
--   lock_table        - 锁表（含 status 字段）
--   distributed_lock  - 分布式锁
--   control_table     - 控制表
