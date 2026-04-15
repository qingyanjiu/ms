#!/bin/bash

# Seata 2.1.0 启动脚本
export SEATA_IP=192.168.100.58

SEATA_HOME=`pwd`

echo "=========================================="
echo "Starting Seata Server 2.1.0..."
echo "Seata Home: $SEATA_HOME"
echo "=========================================="

# 检查 JDK
if ! command -v java &> /dev/null; then
    echo "Error: Java is not installed"
    exit 1
fi

# 检查 JAR
if [ ! -f "$SEATA_HOME/seata-server.jar" ]; then
    echo "Error: seata-server.jar not found"
    exit 1
fi

cd "$SEATA_HOME"

java \
    -Dloader.path=$SEATA_HOME/lib \
    -Dlog.home=$SEATA_HOME/logs \
    -Dspring.config.additional-location=$SEATA_HOME/conf/ \
    -Dlogging.config=$SEATA_HOME/conf/logback-spring.xml \
    -jar $SEATA_HOME/seata-server.jar

echo "Started! PID: $!"
echo "Log: $SEATA_HOME/logs/seata.log"
echo "Log: $SEATA_IP"
echo "Stop: pkill -f seata-server"
