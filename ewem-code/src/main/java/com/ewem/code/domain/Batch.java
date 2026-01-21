package com.ewem.code.domain;

import com.baomidou.mybatisplus.annotation.*;
import com.ewem.common.annotation.Excel;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.Accessors;

import java.io.Serializable;
import java.util.Date;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.EqualsAndHashCode;
import com.ewem.common.core.domain.BaseEntityPlus;

/**
 * 批次对象 ewem_batch
 *
 * @author ewem
 * @date 2021-08-07
 */
@Data
@NoArgsConstructor
@Accessors(chain = true)
@EqualsAndHashCode(callSuper = true)
@TableName("ewem_batch")
public class Batch extends BaseEntityPlus implements Serializable {

    private static final long serialVersionUID = 1L;


    /**
     * 批号
     */
    @Excel(name = "批号")
    private String number;

    /**
     * 产品id
     */
    private Long productId;

    /**
     * 批次状态: 0-待生产 1-生产中 2-已完成 3-已作废
     */
    @Excel(name = "批次状态", readConverterExp = "0=待生产,1=生产中,2=已完成,3=已作废")
    private String batchStatus;

    /**
     * 生产日期
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "生产日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date productionDate;

    /**
     * 过期日期
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "过期日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date expiryDate;

    /**
     * 生产数量
     */
    @Excel(name = "生产数量")
    private Integer quantity;

    /**
     * 生产线
     */
    @Excel(name = "生产线")
    private String productionLine;

    /**
     * 备注
     */
    private String remark;

    @TableField(exist = false)
    private Product product;

}
