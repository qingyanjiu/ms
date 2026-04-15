package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.service.OrderTccService;
import io.seata.rm.tcc.api.BusinessActionContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class OrderTccServiceImpl implements OrderTccService
{
    private static final Logger log = LoggerFactory.getLogger(OrderTccServiceImpl.class);

    @Override
    public boolean createOrder(BusinessActionContext actionContext, String userId, String productCode, int count)
    {
        String orderNo = UUID.randomUUID().toString().replace("-", "");
        log.info("[TCC Try] 创建订单 {} for user {} xid={}",
            orderNo, userId, actionContext.getXid());
        return true;
    }

    @Override
    public boolean commit(BusinessActionContext actionContext)
    {
        log.info("[TCC Confirm] 订单已确认, xid={}", actionContext.getXid());
        return true;
    }

    @Override
    public boolean rollback(BusinessActionContext actionContext)
    {
        log.info("[TCC Cancel] 订单已取消, xid={}", actionContext.getXid());
        return true;
    }
}
