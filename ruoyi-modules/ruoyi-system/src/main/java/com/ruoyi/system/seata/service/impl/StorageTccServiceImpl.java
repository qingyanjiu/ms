package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.service.StorageTccService;
import io.seata.rm.tcc.api.BusinessActionContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class StorageTccServiceImpl implements StorageTccService
{
    private static final Logger log = LoggerFactory.getLogger(StorageTccServiceImpl.class);

    @Override
    public boolean deductStock(BusinessActionContext actionContext, String productCode, int count)
    {
        log.info("[TCC Try] 冻结库存 {} 件, productCode={}, xid={}",
            count, productCode, actionContext.getXid());
        return true;
    }

    @Override
    public boolean commit(BusinessActionContext actionContext)
    {
        String productCode = (String) actionContext.getActionContext("productCode");
        Integer count = (Integer) actionContext.getActionContext("count");
        log.info("[TCC Confirm] 扣减库存 {} 件成功, productCode={}", count, productCode);
        return true;
    }

    @Override
    public boolean rollback(BusinessActionContext actionContext)
    {
        String productCode = (String) actionContext.getActionContext("productCode");
        Integer count = (Integer) actionContext.getActionContext("count");
        log.info("[TCC Cancel] 释放冻结库存 {} 件, productCode={}", count, productCode);
        return true;
    }
}
