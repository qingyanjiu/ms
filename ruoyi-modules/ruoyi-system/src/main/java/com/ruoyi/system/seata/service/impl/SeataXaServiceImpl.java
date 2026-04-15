package com.ruoyi.system.seata.service.impl;

import com.ruoyi.system.seata.service.SeataXaService;
import org.apache.seata.spring.annotation.GlobalTransactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class SeataXaServiceImpl implements SeataXaService
{
    private static final Logger log = LoggerFactory.getLogger(SeataXaServiceImpl.class);

    @Override
    @GlobalTransactional(name = "xa-transfer")
    public void transfer(String fromUserId, String toUserId, int amount)
    {
        log.info("[XA Mode] 转账开始: {} -> {} : {}元", fromUserId, toUserId, amount);
        log.info("[XA Mode] 扣减 {} 账户 {} 元", fromUserId, amount);
        log.info("[XA Mode] 增加 {} 账户 {} 元", toUserId, amount);
        log.info("[XA Mode] 转账完成");
    }
}
