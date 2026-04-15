package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.service.SeataSagaService;
import io.seata.saga.engine.StateMachineEngine;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

@Service
public class SeataSagaServiceImpl implements SeataSagaService
{
    private static final Logger log = LoggerFactory.getLogger(SeataSagaServiceImpl.class);

    @Autowired(required = false)
    private StateMachineEngine stateMachineEngine;

    @Override
    public void placeOrder(String userId, String productCode, int count)
    {
        if (stateMachineEngine == null)
        {
            log.warn("[Saga Mode] StateMachineEngine 未初始化，请确保 saga.json 状态机配置文件已正确配置");
            log.info("[Saga Mode] 模拟下单流程: userId={}, productCode={}, count={}", userId, productCode, count);
            log.info("[Saga Step 1] 检查库存");
            log.info("[Saga Step 2] 冻结库存");
            log.info("[Saga Step 3] 创建订单");
            log.info("[Saga Step 4] 扣减账户");
            log.info("[Saga Step 5] 确认订单");
            return;
        }

        String businessKey = System.currentTimeMillis() + "_" + userId;
        Map<String, Object> startParams = new HashMap<>();
        startParams.put("userId", userId);
        startParams.put("productCode", productCode);
        startParams.put("count", count);

        log.info("[Saga Mode] 启动状态机, businessKey={}", businessKey);
        stateMachineEngine.start("placeOrderStateMachine", businessKey, startParams);
    }
}
