-- =============================================
-- 医疗产品溯源防伪系统 数据库升级脚本
-- 版本: v1.0 -> v1.1
-- 日期: 2024
-- 说明: 添加医疗产品特有字段
-- =============================================

-- 使用数据库
USE ewem;

-- =============================================
-- 1. 产品表 (ewem_product) 扩展字段
-- =============================================
ALTER TABLE ewem_product 
ADD COLUMN approval_number VARCHAR(100) COMMENT '批准文号' AFTER bar_code,
ADD COLUMN manufacturer VARCHAR(200) COMMENT '生产厂商' AFTER approval_number,
ADD COLUMN specification VARCHAR(100) COMMENT '规格型号' AFTER manufacturer,
ADD COLUMN storage_condition VARCHAR(200) COMMENT '存储条件' AFTER specification,
ADD COLUMN validity_period INT COMMENT '有效期(月)' AFTER storage_condition,
ADD COLUMN usage_instruction TEXT COMMENT '使用说明' AFTER validity_period;

-- =============================================
-- 2. 批次表 (ewem_batch) 扩展字段
-- =============================================
ALTER TABLE ewem_batch 
ADD COLUMN batch_status CHAR(1) DEFAULT '0' COMMENT '批次状态: 0-待生产 1-生产中 2-已完成 3-已作废' AFTER product_id,
ADD COLUMN production_date DATE COMMENT '生产日期' AFTER batch_status,
ADD COLUMN expiry_date DATE COMMENT '过期日期' AFTER production_date,
ADD COLUMN quantity INT COMMENT '生产数量' AFTER expiry_date,
ADD COLUMN production_line VARCHAR(100) COMMENT '生产线' AFTER quantity;

-- =============================================
-- 3. 批次环节表 (ewem_batch_link) 扩展字段
-- =============================================
ALTER TABLE ewem_batch_link 
ADD COLUMN operator VARCHAR(50) COMMENT '操作人' AFTER attrs,
ADD COLUMN operate_time DATETIME COMMENT '操作时间' AFTER operator,
ADD COLUMN location VARCHAR(200) COMMENT '操作地点' AFTER operate_time,
ADD COLUMN evidence VARCHAR(500) COMMENT '凭证图片' AFTER location,
ADD COLUMN temperature VARCHAR(20) COMMENT '温度记录(℃)' AFTER evidence,
ADD COLUMN humidity VARCHAR(20) COMMENT '湿度记录(%)' AFTER temperature;

-- =============================================
-- 4. 初始化环节模板数据（医疗产品典型环节）
-- =============================================
-- 先清空原有环节数据（可选，根据实际情况决定是否执行）
-- DELETE FROM ewem_link;

-- 插入医疗产品典型环节
INSERT INTO ewem_link (name, show_name, order_num, visible, remark, create_time) VALUES 
('原料采购', '原料采购', 1, '0', '原材料采购入库环节', NOW()),
('生产加工', '生产加工', 2, '0', '产品生产加工环节', NOW()),
('质量检验', '质量检验', 3, '0', '产品质量检验环节', NOW()),
('入库存储', '入库存储', 4, '0', '成品入库存储环节', NOW()),
('物流配送', '物流配送', 5, '0', '产品物流配送环节', NOW()),
('终端销售', '终端销售', 6, '0', '终端销售环节', NOW())
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- =============================================
-- 5. 初始化产品分类数据（医疗产品分类）
-- =============================================
INSERT INTO ewem_category (name, img, remark, create_time) VALUES 
('药品', '', '药品类产品', NOW()),
('医疗器械', '', '医疗器械类产品', NOW()),
('体外诊断试剂', '', '体外诊断试剂类产品', NOW()),
('保健品', '', '保健品类产品', NOW()),
('医用耗材', '', '医用耗材类产品', NOW())
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- =============================================
-- 升级完成提示
-- =============================================
SELECT '数据库升级完成 v1.0 -> v1.1' AS '升级状态';
