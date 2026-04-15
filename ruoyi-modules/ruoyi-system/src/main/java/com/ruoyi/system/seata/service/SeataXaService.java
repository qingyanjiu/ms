package com.ruoyi.system.seata.service;

public interface SeataXaService
{
    void transfer(String fromUserId, String toUserId, int amount);
}
