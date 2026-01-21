-- =====================================================
-- 医疗产品溯源防伪系统 - 初始化数据脚本
-- 执行前请确保已导入 ewem.sql 和 quartz.sql
-- =====================================================

-- =====================================================
-- 第一部分：数据库表结构补充（添加医疗产品相关字段）
-- =====================================================

-- 1.1 为产品表添加医疗产品字段
ALTER TABLE `ewem_product` 
ADD COLUMN `approval_number` varchar(100) DEFAULT NULL COMMENT '批准文号' AFTER `bar_code`,
ADD COLUMN `manufacturer` varchar(255) DEFAULT NULL COMMENT '生产厂商' AFTER `approval_number`,
ADD COLUMN `specification` varchar(100) DEFAULT NULL COMMENT '规格型号' AFTER `manufacturer`,
ADD COLUMN `storage_condition` varchar(255) DEFAULT NULL COMMENT '存储条件' AFTER `specification`,
ADD COLUMN `validity_period` int DEFAULT NULL COMMENT '有效期(月)' AFTER `storage_condition`,
ADD COLUMN `usage_instruction` text DEFAULT NULL COMMENT '使用说明' AFTER `validity_period`;

-- 1.2 为批次表添加生产相关字段
ALTER TABLE `ewem_batch`
ADD COLUMN `batch_status` char(1) DEFAULT '0' COMMENT '批次状态: 0-待生产 1-生产中 2-已完成 3-已作废' AFTER `product_id`,
ADD COLUMN `production_date` date DEFAULT NULL COMMENT '生产日期' AFTER `batch_status`,
ADD COLUMN `expiry_date` date DEFAULT NULL COMMENT '过期日期' AFTER `production_date`,
ADD COLUMN `quantity` int DEFAULT 0 COMMENT '生产数量' AFTER `expiry_date`,
ADD COLUMN `production_line` varchar(100) DEFAULT NULL COMMENT '生产线' AFTER `quantity`;

-- =====================================================
-- 第二部分：系统基础数据更新
-- =====================================================

-- 2.1 更新部门结构
UPDATE sys_dept SET dept_name = '医疗产品溯源防伪管理中心' WHERE dept_id = 100;
UPDATE sys_dept SET dept_name = '总部' WHERE dept_id = 101;
UPDATE sys_dept SET dept_name = '华南分中心' WHERE dept_id = 102;
UPDATE sys_dept SET dept_name = '产品管理部' WHERE dept_id = 103;
UPDATE sys_dept SET dept_name = '质量监管部' WHERE dept_id = 104;
UPDATE sys_dept SET dept_name = '溯源技术部' WHERE dept_id = 105;
UPDATE sys_dept SET dept_name = '数据分析部' WHERE dept_id = 106;
UPDATE sys_dept SET dept_name = '系统运维部' WHERE dept_id = 107;
UPDATE sys_dept SET dept_name = '区域监管部' WHERE dept_id = 108;
UPDATE sys_dept SET dept_name = '客户服务部' WHERE dept_id = 109;

-- 2.2 更新岗位
UPDATE sys_post SET post_name = '系统管理员', post_code = 'admin' WHERE post_id = 1;
UPDATE sys_post SET post_name = '质量监管员', post_code = 'qa' WHERE post_id = 2;
UPDATE sys_post SET post_name = '溯源专员', post_code = 'trace' WHERE post_id = 3;
UPDATE sys_post SET post_name = '数据分析师', post_code = 'analyst' WHERE post_id = 4;

-- 2.3 更新外链菜单
UPDATE sys_menu SET menu_name = '系统帮助', path = 'https://github.com' WHERE menu_id = 4;

-- 2.4 添加医疗产品相关字典类型
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('产品类型', 'ewem_product_type', '0', 'admin', NOW(), '医疗产品类型'),
('批次状态', 'ewem_batch_status', '0', 'admin', NOW(), '生产批次状态'),
('溯源码状态', 'ewem_code_status', '0', 'admin', NOW(), '溯源码状态');

-- 2.5 添加产品类型字典数据
INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, '药品', '1', 'ewem_product_type', '0', 'admin', NOW()),
(2, '医疗器械', '2', 'ewem_product_type', '0', 'admin', NOW()),
(3, '体外诊断试剂', '3', 'ewem_product_type', '0', 'admin', NOW());

-- 2.6 添加批次状态字典数据
INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, '待生产', '0', 'ewem_batch_status', '0', 'admin', NOW()),
(2, '生产中', '1', 'ewem_batch_status', '0', 'admin', NOW()),
(3, '已完成', '2', 'ewem_batch_status', '0', 'admin', NOW()),
(4, '已作废', '3', 'ewem_batch_status', '0', 'admin', NOW());

-- 2.7 添加溯源码状态字典数据
INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, '未激活', '0', 'ewem_code_status', '0', 'admin', NOW()),
(2, '已激活', '1', 'ewem_code_status', '0', 'admin', NOW()),
(3, '已作废', '2', 'ewem_code_status', '0', 'admin', NOW());

-- 2.8 更新通知公告
DELETE FROM sys_notice;
INSERT INTO sys_notice (notice_title, notice_type, notice_content, status, create_by, create_time) VALUES
('医疗产品溯源防伪系统正式上线', '2', '医疗产品溯源防伪系统已正式上线运行，请各部门按照操作规范使用系统，确保医疗产品全程可追溯。', '0', 'admin', NOW()),
('关于加强医疗产品溯源码管理的通知', '1', '为确保医疗产品安全，请各生产企业严格按照规范生成和使用溯源码，做好产品全生命周期追溯管理。', '0', 'admin', NOW());

-- =====================================================
-- 第三部分：医疗产品业务数据
-- =====================================================

-- 3.1 插入医疗产品分类
INSERT INTO `ewem_category` (`name`, `img`, `status`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
('药品', NULL, '0', '0', 'admin', NOW(), '各类药品，包括化学药、中成药、生物制品'),
('医疗器械', NULL, '0', '0', 'admin', NOW(), '医疗器械设备，包括一类、二类、三类器械'),
('体外诊断试剂', NULL, '0', '0', 'admin', NOW(), '诊断检测试剂，如血糖试纸、抗原检测等');

-- 3.2 插入医疗产品数据
INSERT INTO `ewem_product` (`code`, `name`, `bar_code`, `approval_number`, `manufacturer`, `specification`, `storage_condition`, `validity_period`, `usage_instruction`, `category_id`, `attrs`, `content`, `status`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
('YP001', '阿莫西林胶囊', '6901234567890', '国药准字H20000001', '华北制药股份有限公司', '0.5g*24粒/盒', '密封，阴凉干燥处保存', 36, '口服，成人一次0.5g，一日3次', 1, '[{"name":"适应症","value":"呼吸道感染、泌尿道感染"}]', '广谱抗生素，用于敏感菌所致的感染', '0', '0', 'admin', NOW(), '处方药'),
('YP002', '布洛芬缓释胶囊', '6901234567891', '国药准字H20000002', '中美史克制药有限公司', '0.3g*20粒/盒', '密封，常温保存', 24, '口服，成人一次0.3g，一日2次', 1, '[{"name":"适应症","value":"发热、头痛、关节痛"}]', '解热镇痛药，用于缓解轻至中度疼痛', '0', '0', 'admin', NOW(), 'OTC甲类'),
('YP003', '复方丹参滴丸', '6901234567892', '国药准字Z20000003', '天津天士力制药集团', '27mg*180丸/瓶', '密封，阴凉处保存', 36, '舌下含服，一次10丸，一日3次', 1, '[{"name":"功能主治","value":"活血化瘀，理气止痛"}]', '用于气滞血瘀所致的胸痹', '0', '0', 'admin', NOW(), 'OTC甲类'),
('YP004', '六味地黄丸', '6901234567893', '国药准字Z20000004', '北京同仁堂科技发展股份有限公司', '9g*10丸/盒', '密封，阴凉干燥处保存', 48, '口服，一次1丸，一日2次', 1, '[{"name":"功能主治","value":"滋阴补肾"}]', '用于肾阴亏损，头晕耳鸣', '0', '0', 'admin', NOW(), 'OTC甲类'),
('YP005', '重组人胰岛素注射液', '6901234567894', '国药准字S20000005', '甘李药业股份有限公司', '3ml:300单位/支', '2-8℃冷藏保存', 24, '皮下注射，剂量遵医嘱', 1, '[{"name":"适应症","value":"糖尿病"}]', '用于治疗糖尿病', '0', '0', 'admin', NOW(), '处方药，冷链'),
('QX001', '一次性使用医用口罩', '6901234567895', '鲁械注准20200001', '山东威高集团', '17.5cm*9.5cm*50只/盒', '常温干燥处保存', 36, '一次性使用', 2, '[{"name":"材质","value":"无纺布"}]', '医用防护口罩', '0', '0', 'admin', NOW(), '一类医疗器械'),
('QX002', '电子血压计', '6901234567896', '粤械注准20200002', '深圳迈瑞生物医疗电子股份有限公司', 'BP-100型', '常温保存，避免潮湿', 60, '按说明书操作', 2, '[{"name":"测量方式","value":"示波法"}]', '家用电子血压计', '0', '0', 'admin', NOW(), '二类医疗器械'),
('QX003', '心脏起搏器', '6901234567897', '国械注准20200003', '上海微创医疗器械集团', 'PM-2000型', '无菌包装，常温保存', 120, '植入手术，遵医嘱', 2, '[{"name":"类型","value":"双腔起搏器"}]', '植入式心脏起搏器', '0', '0', 'admin', NOW(), '三类医疗器械'),
('QX004', '血糖试纸', '6901234567898', '粤械注准20200004', '三诺生物传感股份有限公司', '50片/盒', '密封，阴凉干燥处保存', 18, '配合血糖仪使用', 3, '[{"name":"检测原理","value":"葡萄糖氧化酶法"}]', '体外诊断试剂', '0', '0', 'admin', NOW(), '体外诊断试剂'),
('QX005', '新冠病毒抗原检测试剂盒', '6901234567899', '国械注准20220005', '广州万孚生物技术股份有限公司', '25人份/盒', '2-30℃保存', 12, '鼻拭子采样，15分钟出结果', 3, '[{"name":"检测原理","value":"胶体金法"}]', '新冠病毒抗原快速检测', '0', '0', 'admin', NOW(), '体外诊断试剂');

-- 3.3 插入生产批次数据
INSERT INTO `ewem_batch` (`number`, `product_id`, `batch_status`, `production_date`, `expiry_date`, `quantity`, `production_line`, `status`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
('AMX20240101', 1, '2', '2024-01-01', '2027-01-01', 10000, 'GMP生产线A', '0', '0', 'admin', NOW(), '阿莫西林胶囊-2024年1月第1批'),
('AMX20240115', 1, '2', '2024-01-15', '2027-01-15', 8000, 'GMP生产线A', '0', '0', 'admin', NOW(), '阿莫西林胶囊-2024年1月第2批'),
('BLF20240101', 2, '2', '2024-01-01', '2026-01-01', 5000, 'GMP生产线B', '0', '0', 'admin', NOW(), '布洛芬缓释胶囊'),
('FDS20240101', 3, '2', '2024-01-01', '2027-01-01', 15000, 'GMP生产线C', '0', '0', 'admin', NOW(), '复方丹参滴丸'),
('YDS20240101', 5, '2', '2024-01-01', '2026-01-01', 3000, '生物制品车间', '0', '0', 'admin', NOW(), '胰岛素注射液'),
('KZ20240101', 6, '2', '2024-01-01', '2027-01-01', 100000, '无菌车间', '0', '0', 'admin', NOW(), '医用口罩'),
('XYJ20240101', 7, '2', '2024-01-01', '2029-01-01', 500, '电子设备生产线', '0', '0', 'admin', NOW(), '电子血压计'),
('XTS20240101', 9, '2', '2024-01-01', '2025-07-01', 20000, '试剂生产线', '0', '0', 'admin', NOW(), '血糖试纸'),
('XG20240101', 10, '2', '2024-01-01', '2025-01-01', 50000, '诊断试剂车间', '0', '0', 'admin', NOW(), '新冠抗原检测');

-- 3.4 插入溯源环节模板
INSERT INTO `ewem_link` (`name`, `show_name`, `order_num`, `visible`, `status`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
('原料采购', '原料采购', 1, '0', '0', '0', 'admin', NOW(), '原材料采购入库环节'),
('生产加工', '生产加工', 2, '0', '0', '0', 'admin', NOW(), '产品生产制造环节'),
('质量检验', '质量检验', 3, '0', '0', '0', 'admin', NOW(), '产品质量检测环节'),
('包装入库', '包装入库', 4, '0', '0', '0', 'admin', NOW(), '产品包装入库环节'),
('物流配送', '物流配送', 5, '0', '0', '0', 'admin', NOW(), '产品物流运输环节'),
('经销商', '经销商入库', 6, '0', '0', '0', 'admin', NOW(), '经销商收货入库'),
('终端销售', '医院/药店', 7, '0', '0', '0', 'admin', NOW(), '终端销售点');

-- 3.5 插入码申请数据
INSERT INTO `ewem_apply` (`name`, `quantity`, `apply_status`, `batch_id`, `status`, `anti_length`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
('阿莫西林胶囊-2024年1月第1批码申请', 10000, '2', 1, '0', 6, '0', 'admin', '2024-01-02 09:00:00', '已完成生成'),
('阿莫西林胶囊-2024年1月第2批码申请', 8000, '2', 2, '0', 6, '0', 'admin', '2024-01-16 10:00:00', '已完成生成'),
('布洛芬缓释胶囊码申请', 5000, '2', 3, '0', 6, '0', 'admin', '2024-01-03 11:00:00', '已完成生成'),
('复方丹参滴丸码申请', 15000, '2', 4, '0', 6, '0', 'admin', '2024-01-04 14:00:00', '已完成生成'),
('胰岛素注射液码申请', 3000, '2', 5, '0', 6, '0', 'admin', '2024-01-05 09:30:00', '已完成生成'),
('医用口罩码申请', 100000, '1', 6, '0', 6, '0', 'admin', '2024-01-06 08:00:00', '生成中'),
('电子血压计码申请', 500, '0', 7, '0', 6, '0', 'admin', NOW(), '待审核'),
('血糖试纸码申请', 20000, '0', 8, '0', 6, '0', 'admin', NOW(), '待审核');

-- 3.6 插入溯源码数据
INSERT INTO `ewem_code` (`code`, `batch_id`, `scan_num`, `first_scan_time`, `anti_code`, `status`, `del_flag`, `create_by`, `create_time`) VALUES
('EWEM2024010100001', 1, 5, '2024-01-20 10:30:00', 'AC001', '0', '0', 'admin', NOW()),
('EWEM2024010100002', 1, 3, '2024-01-21 14:20:00', 'AC002', '0', '0', 'admin', NOW()),
('EWEM2024010100003', 1, 0, NULL, 'AC003', '0', '0', 'admin', NOW()),
('EWEM2024010100004', 2, 2, '2024-01-25 09:15:00', 'AC004', '0', '0', 'admin', NOW()),
('EWEM2024010100005', 3, 8, '2024-01-18 16:45:00', 'AC005', '0', '0', 'admin', NOW()),
('EWEM2024010100006', 4, 12, '2024-01-15 11:00:00', 'AC006', '0', '0', 'admin', NOW()),
('EWEM2024010100007', 5, 1, '2024-01-28 08:30:00', 'AC007', '0', '0', 'admin', NOW()),
('EWEM2024010100008', 6, 25, '2024-01-10 13:20:00', 'AC008', '0', '0', 'admin', NOW()),
('EWEM2024010100009', 7, 4, '2024-01-22 15:40:00', 'AC009', '0', '0', 'admin', NOW()),
('EWEM2024010100010', 8, 15, '2024-01-12 10:10:00', 'AC010', '0', '0', 'admin', NOW());

-- 3.7 插入扫码记录
INSERT INTO `ewem_scan_log` (`code`, `longitude`, `latitude`, `user_name`, `scan_time`, `create_time`) VALUES
('EWEM2024010100001', '116.407526', '39.904030', '张先生', '2024-01-20 10:30:00', NOW()),
('EWEM2024010100001', '116.397128', '39.916527', '李女士', '2024-01-20 14:20:00', NOW()),
('EWEM2024010100005', '121.473701', '31.230416', '王先生', '2024-01-18 16:45:00', NOW()),
('EWEM2024010100006', '113.264385', '23.129112', '赵女士', '2024-01-15 11:00:00', NOW()),
('EWEM2024010100008', '114.057868', '22.543099', '陈先生', '2024-01-10 13:20:00', NOW()),
('EWEM2024010100010', '120.153576', '30.287459', '刘女士', '2024-01-12 10:10:00', NOW()),
('EWEM2024010100001', '116.383331', '39.902798', '周先生', '2024-01-21 09:00:00', NOW()),
('EWEM2024010100006', '113.280637', '23.125178', '吴女士', '2024-01-16 10:30:00', NOW());

-- 3.8 插入批次环节流转记录
INSERT INTO `ewem_batch_link` (`batch_id`, `link_id`, `attrs`, `status`, `del_flag`, `create_by`, `create_time`, `remark`) VALUES
(1, 1, '[{"name":"供应商","value":"河北医药原料有限公司"},{"name":"原料批号","value":"YL20231220"},{"name":"检验报告","value":"合格"}]', '0', '0', 'admin', '2023-12-20 08:00:00', '原料验收合格'),
(1, 2, '[{"name":"生产车间","value":"GMP车间A"},{"name":"生产人员","value":"李四"},{"name":"生产温度","value":"22℃"}]', '0', '0', 'admin', '2023-12-25 09:00:00', 'GMP标准生产'),
(1, 3, '[{"name":"检验员","value":"王五"},{"name":"检验项目","value":"含量、溶出度、微生物"},{"name":"检验结论","value":"符合药典标准"}]', '0', '0', 'admin', '2023-12-28 14:00:00', '检验合格'),
(1, 4, '[{"name":"包装规格","value":"0.5g*24粒/盒"},{"name":"入库数量","value":"10000盒"},{"name":"库位","value":"A区-01"}]', '0', '0', 'admin', '2023-12-30 10:00:00', '包装完成入库'),
(1, 5, '[{"name":"物流公司","value":"顺丰医药物流"},{"name":"运输方式","value":"冷链运输"},{"name":"运单号","value":"SF2024010200001"}]', '0', '0', 'admin', '2024-01-02 06:00:00', '冷链运输'),
(1, 6, '[{"name":"经销商","value":"北京医药有限公司"},{"name":"收货人","value":"经销商B"},{"name":"验收结果","value":"合格"}]', '0', '0', 'admin', '2024-01-05 10:00:00', '验收入库'),
(1, 7, '[{"name":"终端","value":"北京协和医院药房"},{"name":"药师","value":"药师C"},{"name":"上架时间","value":"2024-01-10 09:00:00"}]', '0', '0', 'admin', '2024-01-10 09:00:00', '上架销售');

-- =====================================================
-- 完成提示
-- =====================================================
SELECT '========================================' AS '';
SELECT '医疗产品溯源防伪系统数据初始化完成！' AS message;
SELECT '========================================' AS '';
SELECT '产品数量：10' AS info;
SELECT '批次数量：9' AS info;
SELECT '溯源码数量：10' AS info;
SELECT '码申请数量：8' AS info;
SELECT '扫码记录：8' AS info;
SELECT '环节模板：7' AS info;
SELECT '========================================' AS '';
SELECT '默认账号：admin / admin123' AS info;
SELECT '========================================' AS '';

-- =====================================================
-- 第四部分：权限配置（重要！）
-- =====================================================

-- 4.1 为admin角色添加所有医疗产品溯源相关菜单权限
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) 
SELECT 1, menu_id FROM sys_menu 
WHERE menu_id >= 1061 AND menu_id <= 1160;

-- 4.2 添加码申请审核权限按钮
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark) 
SELECT '码申请审核', menu_id, 5, '#', '', 1, 0, 'F', '0', '0', 'ewem:apply:audit', '#', 'admin', NOW(), '码申请审核按钮'
FROM sys_menu WHERE menu_name = '码申请' AND menu_type = 'C' LIMIT 1
ON DUPLICATE KEY UPDATE menu_name = menu_name;

-- 4.3 为admin角色添加审核权限
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) 
SELECT 1, menu_id FROM sys_menu WHERE perms = 'ewem:apply:audit';

