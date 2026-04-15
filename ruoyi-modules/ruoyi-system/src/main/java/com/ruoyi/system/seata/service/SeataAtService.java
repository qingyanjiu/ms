package com.ruoyi.system.seata.service;

import com.ruoyi.system.seata.domain.SeataOrder;

public interface SeataAtService
{
    void createOrder(String userId, String productCode, int count);
    SeataOrder getOrder(String orderNo);
}
