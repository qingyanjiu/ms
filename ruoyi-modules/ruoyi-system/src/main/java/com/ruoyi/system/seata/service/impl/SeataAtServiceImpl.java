package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.domain.SeataOrder;
import com.ruoyi.system.seata.service.SeataAtService;
import io.seata.core.context.RootContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.Date;
import java.util.UUID;

@Service
public class SeataAtServiceImpl implements SeataAtService
{
    private static final Logger log = LoggerFactory.getLogger(SeataAtServiceImpl.class);

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void createOrder(String userId, String productCode, int count)
    {
        log.info("[AT Mode] 当前 XID: {}", RootContext.getXID());

        SeataOrder order = new SeataOrder();
        order.setOrderNo(UUID.randomUUID().toString().replace("-", ""));
        order.setUserId(userId);
        order.setProductCode(productCode);
        order.setCount(count);
        order.setTotalAmount(BigDecimal.valueOf(count * 100));
        order.setStatus(1);
        order.setGmtCreate(new Date());
        order.setGmtModified(new Date());

        log.info("[AT Mode] 订单创建成功: {}", order.getOrderNo());
    }

    @Override
    public SeataOrder getOrder(String orderNo)
    {
        log.info("[AT Mode] 查询订单: {}", orderNo);
        return null;
    }
}
