package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.service.AccountTccService;
import io.seata.rm.tcc.api.BusinessActionContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class AccountTccServiceImpl implements AccountTccService
{
    private static final Logger log = LoggerFactory.getLogger(AccountTccServiceImpl.class);

    @Override
    public boolean deduct(BusinessActionContext actionContext, String userId, int amount)
    {
        log.info("[TCC Try] 冻结账户 {} 元, userId={}, xid={}",
            amount, userId, actionContext.getXid());
        return true;
    }

    @Override
    public boolean commit(BusinessActionContext actionContext)
    {
        String userId = (String) actionContext.getActionContext("userId");
        Integer amount = (Integer) actionContext.getActionContext("amount");
        log.info("[TCC Confirm] 扣除账户 {} 元成功, userId={}", amount, userId);
        return true;
    }

    @Override
    public boolean rollback(BusinessActionContext actionContext)
    {
        String userId = (String) actionContext.getActionContext("userId");
        Integer amount = (Integer) actionContext.getActionContext("amount");
        log.info("[TCC Cancel] 释放冻结 {} 元, userId={}", amount, userId);
        return true;
    }
}
