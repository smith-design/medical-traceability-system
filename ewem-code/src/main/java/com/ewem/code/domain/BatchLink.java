package com.ewem.code.domain;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.extension.handlers.JacksonTypeHandler;
import com.ewem.common.annotation.Excel;
import com.ewem.common.core.domain.BaseEntityPlus;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.experimental.Accessors;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * 批次环节记录对象 ewem_batch_link
 *
 * @author ewem
 * @date 2021-08-01
 */
@Data
@NoArgsConstructor
@Accessors(chain = true)
@EqualsAndHashCode(callSuper = true)
@TableName(value = "ewem_batch_link", autoResultMap = true)
public class BatchLink extends BaseEntityPlus implements Serializable {

    private static final long serialVersionUID = 1L;


    /**
     * 批次ID
     */
    private Long batchId;

    @TableField(exist = false)
    private Batch batch;

    /**
     * 环节ID
     */
    private Long linkId;

    @TableField(exist = false)
    private Link link;

    /**
     * 动态参数
     */
    @TableField(typeHandler = JacksonTypeHandler.class)
    private List<BaseAttrs> attrs;

    /**
     * 操作人
     */
    @Excel(name = "操作人")
    private String operator;

    /**
     * 操作时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "操作时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date operateTime;

    /**
     * 操作地点
     */
    @Excel(name = "操作地点")
    private String location;

    /**
     * 凭证图片
     */
    private String evidence;

    /**
     * 温度记录（冷链）
     */
    @Excel(name = "温度(℃)")
    private String temperature;

    /**
     * 湿度记录
     */
    @Excel(name = "湿度(%)")
    private String humidity;

    /**
     * 备注
     */
    private String remark;

}
