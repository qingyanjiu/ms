# Seata 分布式事务配置说明

## 1. 启动 Seata

```bash
cd docker
docker-compose up -d seata
```

## 2. 初始化数据库

首次使用需要初始化 Seata 数据库：

```bash
# 进入 MySQL 容器
docker exec -it ruoyi-mysql mysql -uroot -p

# 执行初始化脚本（在宿主机上执行）
docker exec -i ruoyi-mysql mysql -uroot -ppassword < seata/conf/seata-init.sql
```

或者手动执行：
```sql
source /path/to/seata/conf/seata-init.sql;
```

## 3. Nacos 配置

Seata Server 配置已通过 registry.conf 指向 Nacos，需要在 Nacos 中添加配置：

### 添加配置到 Nacos

在 Nacos 控制台 (http://127.0.0.1:8848/nacos) 中添加配置：

**配置ID**: `seataServer.properties`
**配置格式**: Properties
**配置内容**:

```properties
# Seata Server 在 Nacos 中的配置
store.mode=file
store.file.dir=file_store/data
store.file.maxBranchSessionSize=16384
store.file.maxGlobalSessionSize=512
store.file.fileWriteBufferCacheSize=16384
store.file.flushDiskMode=async
store.file.sessionReloadReadSize=100
store.db.datasource=druid
store.db.dbType=mysql
store.db.driverClassName=com.mysql.jdbc.Driver
store.db.url=jdbc:mysql://ruoyi-mysql:3306/seata?useUnicode=true&rewriteBatchedStatements=true&serverTimezone=UTC
store.db.user=root
store.db.password=password
store.db.minConn=5
store.db.maxConn=30
store.db.globalTable=global_table
store.db.branchTable=branch_table
store.db.queryGlobalTableTimeout=3000
store.db.lockTable=lock_table

# 事务分组
service.vgroupMapping.default_tx_group=default
service.default.grouplist=seata:8091
service.enableDegrade=false
service.disableGlobalTransaction=false

# 客户端配置
client.rm.asyncCommitBufferLimit=10000
client.rm.lockRetryInterval=10
client.rm.lockRetryTimes=30
client.rm.lockRetryPolicyBranchRollbackOnConflict=true
client.rm.reportRetryCount=5
client.rm.tableMetaCheckerEnabled=true
client.tm.commitRetryCount=5
client.tm.rollbackRetryCount=5

# 事务超时时间（毫秒）
client.tm.defaultGlobalTransactionTimeout=60000

# 序列号生成
client.rm.checkAuth=false
```

## 4. 微服务接入

### 方式一：使用 file 模式（当前配置）

当前配置使用 file 模式，不需要额外数据库配置，适合开发测试。

### 方式二：使用 db 模式（生产推荐）

1. 修改 Seata 配置使用 MySQL 存储：

```properties
store.mode=db
store.db.datasource=druid
store.db.dbType=mysql
store.db.driverClassName=com.mysql.cj.jdbc.Driver
store.db.url=jdbc:mysql://ruoyi-mysql:3306/seata?useUnicode=true&rewriteBatchedStatements=true&serverTimezone=Asia/Shanghai
store.db.user=root
store.db.password=password
```

2. 确保执行了 seata-init.sql 初始化数据库

## 5. 业务代码使用

### 添加依赖

在需要使用分布式事务的微服务 pom.xml 中添加：

```xml
<dependency>
    <groupId>com.ruoyi</groupId>
    <artifactId>ruoyi-common-seata</artifactId>
</dependency>
```

### 使用 AT 模式

```java
@GlobalTransactional(rollbackFor = Exception.class)
public void createOrder(OrderDTO order) {
    // 业务代码，像本地事务一样写即可
    orderService.create(order);
    inventoryService.deduct(order.getProductId());
}
```

## 6. 注意事项

1. **undo_log 表**：每个使用 AT 模式的业务数据库都需要创建 `undo_log` 表
2. **Seata 版本**：当前使用 1.8.0，与 Spring Cloud Alibaba 2025.x 兼容
3. **注册中心**：Seata 通过 Nacos 进行服务注册和配置管理
4. **端口冲突**：确保 8091 端口未被占用

## 7. 验证 Seata 是否正常

1. 检查 Seata 容器是否正常运行：
```bash
docker ps | grep seata
```

2. 访问 Nacos 服务列表，确认 `seata-server` 已注册：
```
http://127.0.0.1:8848/nacos
```

3. 查看 Seata 日志：
```bash
docker logs seata
```

## 8. 故障排查

| 问题 | 解决方案 |
|------|---------|
| Seata 启动失败 | 检查 Nacos 是否已启动 |
| 微服务无法连接 Seata | 检查 registry.conf 中的 Nacos 地址 |
| 事务不生效 | 确认添加了 @GlobalTransactional 注解 |
| 回滚失败 | 检查 undo_log 表是否创建 |
