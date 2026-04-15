package com.ruoyi.system.seata.service;

public interface SeataSagaService
{
    void placeOrder(String userId, String productCode, int count);
}
