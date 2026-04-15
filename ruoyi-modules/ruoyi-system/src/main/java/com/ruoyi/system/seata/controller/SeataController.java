package com.ruoyi.system.seata.controller;

import com.ruoyi.common.core.web.domain.AjaxResult;
import com.ruoyi.system.seata.service.SeataAtService;
import com.ruoyi.system.seata.service.SeataSagaService;
import com.ruoyi.system.seata.service.SeataXaService;
import com.ruoyi.system.seata.service.AccountTccService;
import com.ruoyi.system.seata.service.OrderTccService;
import com.ruoyi.system.seata.service.StorageTccService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/seata")
public class SeataController
{
    @Autowired
    private SeataAtService seataAtService;

    @Autowired
    private AccountTccService accountTccService;

    @Autowired
    private OrderTccService orderTccService;

    @Autowired
    private StorageTccService storageTccService;

    @Autowired
    private SeataXaService seataXaService;

    @Autowired
    private SeataSagaService seataSagaService;

    @GetMapping("/health")
    public AjaxResult health()
    {
        return AjaxResult.success("Seata Client OK");
    }

    @PostMapping("/at/order")
    public AjaxResult createAtOrder(
        @RequestParam(defaultValue = "user001") String userId,
        @RequestParam(defaultValue = "P001") String productCode,
        @RequestParam(defaultValue = "2") int count
    )
    {
        seataAtService.createOrder(userId, productCode, count);
        return AjaxResult.success("AT 模式订单创建成功");
    }

    @PostMapping("/tcc/order")
    public AjaxResult createTccOrder(
        @RequestParam(defaultValue = "user001") String userId,
        @RequestParam(defaultValue = "P001") String productCode,
        @RequestParam(defaultValue = "2") int count
    )
    {
        accountTccService.deduct(null, userId, count * 100);
        storageTccService.deductStock(null, productCode, count);
        orderTccService.createOrder(null, userId, productCode, count);
        return AjaxResult.success("TCC 模式订单创建成功");
    }

    @PostMapping("/xa/transfer")
    public AjaxResult transfer(
        @RequestParam(defaultValue = "user001") String fromUserId,
        @RequestParam(defaultValue = "user002") String toUserId,
        @RequestParam(defaultValue = "100") int amount
    )
    {
        seataXaService.transfer(fromUserId, toUserId, amount);
        return AjaxResult.success("XA 模式转账成功");
    }

    @PostMapping("/saga/order")
    public AjaxResult placeSagaOrder(
        @RequestParam(defaultValue = "user001") String userId,
        @RequestParam(defaultValue = "P001") String productCode,
        @RequestParam(defaultValue = "2") int count
    )
    {
        seataSagaService.placeOrder(userId, productCode, count);
        return AjaxResult.success("Saga 模式订单已提交");
    }
}
