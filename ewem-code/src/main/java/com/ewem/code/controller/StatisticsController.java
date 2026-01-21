package com.ewem.code.controller;

import com.ewem.common.core.controller.BaseController;
import com.ewem.common.core.domain.AjaxResult;
import com.ewem.code.service.IProductService;
import com.ewem.code.service.IBatchService;
import com.ewem.code.service.ICodeService;
import com.ewem.code.service.IScanLogService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

/**
 * 统计数据Controller
 * 
 * @author ewem
 * @date 2024-01-01
 */
@RequiredArgsConstructor(onConstructor_ = @Autowired)
@RestController
@RequestMapping("/ewem/statistics")
public class StatisticsController extends BaseController {

    private final IProductService productService;
    private final IBatchService batchService;
    private final ICodeService codeService;
    private final IScanLogService scanLogService;

    /**
     * 获取首页统计数据
     */
    @GetMapping("/dashboard")
    public AjaxResult getDashboardStats() {
        Map<String, Object> stats = new HashMap<>();
        
        // 产品总数
        stats.put("productCount", productService.count());
        // 批次总数
        stats.put("batchCount", batchService.count());
        // 溯源码总数
        stats.put("codeCount", codeService.count());
        // 扫码次数
        stats.put("scanCount", scanLogService.count());
        
        return AjaxResult.success(stats);
    }
}
