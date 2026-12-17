-- ============================================================
-- 校园智服 · 智慧校园综合服务平台（评价模块：校园避雷针）· 数据库建表脚本 V2.0
-- 数据库：campus_review   MySQL 8.0 / utf8mb4
-- 说明：本脚本只建表（23 张 = 原 15 表 + M3 增强 + 8 张新表），不删除已有表；重建请先手动 DROP DATABASE。
-- 库名沿用 campus_review（兼容既有演示工程）；P0 板块 M1 账号 / M2 档案 / M3 评价 / M4 生活服务 / M5 资讯 / M6 消息 / M7 后台 / M8 看板。
-- 约定：表名/字段小写下划线；主键 id；外键 xxx_id；字符集 utf8mb4；时间 DATETIME。
-- ============================================================

CREATE DATABASE IF NOT EXISTS campus_review DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_review;
SET NAMES utf8mb4;

-- 1. 用户（学生 / 教师 / 商家 / 审核员 / 管理员）
CREATE TABLE IF NOT EXISTS `user` (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户主键',
  username VARCHAR(50) NOT NULL COMMENT '登录账号',
  password_hash VARCHAR(128) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 哈希（Base64）',
  salt VARCHAR(64) NOT NULL COMMENT '随机盐（Base64）',
  nickname VARCHAR(50) NOT NULL COMMENT '昵称',
  role_code VARCHAR(16) NOT NULL DEFAULT 'STUDENT' COMMENT 'STUDENT/TEACHER/MERCHANT/REVIEWER/ADMIN',
  student_no VARCHAR(30) DEFAULT NULL COMMENT '学号（教师账号填工号）',
  college VARCHAR(50) DEFAULT NULL COMMENT '学院',
  major VARCHAR(50) DEFAULT NULL COMMENT '专业或教研室',
  grade VARCHAR(20) DEFAULT NULL COMMENT '年级（如 2024 级）',
  teacher_id BIGINT DEFAULT NULL COMMENT '教师账号绑定的 teacher.id',
  vendor_id BIGINT DEFAULT NULL COMMENT '商家账号绑定的 vendor.id',
  verify_status TINYINT NOT NULL DEFAULT 1 COMMENT '身份审核：0待审核 1已通过 2已驳回',
  credit_score INT NOT NULL DEFAULT 100 COMMENT '信誉分 0-100',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_username (username),
  UNIQUE KEY uk_user_student_no (student_no),
  KEY idx_user_role (role_code),
  KEY idx_user_teacher (teacher_id),
  KEY idx_user_vendor (vendor_id),
  CONSTRAINT chk_user_role CHECK (role_code IN ('STUDENT','TEACHER','MERCHANT','REVIEWER','ADMIN')),
  CONSTRAINT chk_user_credit CHECK (credit_score BETWEEN 0 AND 100),
  CONSTRAINT chk_user_verify CHECK (verify_status IN (0,1,2)),
  CONSTRAINT chk_user_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户';

-- 2. 教师档案
CREATE TABLE IF NOT EXISTS teacher (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '教师主键',
  name VARCHAR(50) NOT NULL COMMENT '教师姓名',
  title VARCHAR(50) DEFAULT NULL COMMENT '职称',
  college VARCHAR(50) NOT NULL COMMENT '所属学院',
  description VARCHAR(255) DEFAULT NULL COMMENT '简介',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_teacher_college (college),
  CONSTRAINT chk_teacher_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师档案';

-- 3. 课程档案
CREATE TABLE IF NOT EXISTS course (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '课程主键',
  course_code VARCHAR(30) NOT NULL COMMENT '课程号',
  name VARCHAR(100) NOT NULL COMMENT '课程名称',
  college VARCHAR(50) NOT NULL COMMENT '开课学院',
  credit DECIMAL(3,1) NOT NULL DEFAULT 2.0 COMMENT '学分',
  teacher_id BIGINT NOT NULL COMMENT '主讲教师（第一版一课程一主讲）',
  term VARCHAR(30) NOT NULL COMMENT '开课学期，如 2026-2027-1',
  category VARCHAR(30) DEFAULT NULL COMMENT '课程类别：专业课/公共课/选修课',
  description VARCHAR(500) DEFAULT NULL COMMENT '课程简介',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_course_code_term (course_code, term),
  KEY idx_course_teacher (teacher_id),
  KEY idx_course_college (college),
  KEY idx_course_name (name),
  CONSTRAINT fk_course_teacher FOREIGN KEY (teacher_id) REFERENCES teacher (id),
  CONSTRAINT chk_course_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程档案';

-- 4. 食堂
CREATE TABLE IF NOT EXISTS canteen (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '食堂主键',
  name VARCHAR(60) NOT NULL COMMENT '食堂名称',
  campus VARCHAR(50) NOT NULL COMMENT '校区/区域',
  floors TINYINT NOT NULL DEFAULT 1 COMMENT '楼层数',
  location VARCHAR(100) DEFAULT NULL COMMENT '位置说明',
  description VARCHAR(255) DEFAULT NULL COMMENT '简介',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_canteen_name (name),
  CONSTRAINT chk_canteen_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='食堂';

-- 5. 经营点（食堂内的独立窗口 / 店铺）
CREATE TABLE IF NOT EXISTS vendor (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '经营点主键',
  canteen_id BIGINT NOT NULL COMMENT '所属食堂（窗口与店铺都挂在食堂下）',
  vendor_type TINYINT NOT NULL COMMENT '1=独立窗口 2=店铺',
  name VARCHAR(60) NOT NULL COMMENT '窗口名/店铺名',
  floor TINYINT NOT NULL DEFAULT 1 COMMENT '所在楼层',
  position VARCHAR(60) DEFAULT NULL COMMENT '位置（如 一楼东侧）',
  category VARCHAR(30) DEFAULT NULL COMMENT '品类：自选/面食/奶茶/炸鸡…',
  description VARCHAR(255) DEFAULT NULL COMMENT '简介',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1营业 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_vendor_canteen (canteen_id),
  KEY idx_vendor_type (vendor_type),
  CONSTRAINT fk_vendor_canteen FOREIGN KEY (canteen_id) REFERENCES canteen (id),
  CONSTRAINT chk_vendor_type CHECK (vendor_type IN (1,2)),
  CONSTRAINT chk_vendor_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='经营点（窗口/店铺）';

-- 6. 菜品（挂在窗口/店铺下；同名菜在不同窗口是两条独立记录）
CREATE TABLE IF NOT EXISTS dish (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '菜品主键',
  vendor_id BIGINT NOT NULL COMMENT '所属窗口/店铺',
  name VARCHAR(60) NOT NULL COMMENT '菜品名称（不做全局唯一）',
  price DECIMAL(6,2) NOT NULL DEFAULT 0.00 COMMENT '参考价格',
  category VARCHAR(30) DEFAULT NULL COMMENT '菜品分类：主食/小炒/饮品…',
  description VARCHAR(255) DEFAULT NULL COMMENT '简介',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1在售 0停用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_dish_vendor (vendor_id),
  KEY idx_dish_name (name),
  CONSTRAINT fk_dish_vendor FOREIGN KEY (vendor_id) REFERENCES vendor (id),
  CONSTRAINT chk_dish_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜品';

-- 7. 购买凭证（课程=选课凭证，菜品=消费凭证；由平台核实）
CREATE TABLE IF NOT EXISTS purchase_proof (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '凭证主键',
  user_id BIGINT NOT NULL COMMENT '提交学生',
  target_type VARCHAR(10) NOT NULL COMMENT 'COURSE / DISH',
  target_id BIGINT NOT NULL COMMENT '课程 id 或菜品 id',
  proof_no VARCHAR(80) NOT NULL COMMENT '凭证编号（订单号/选课记录号）',
  consume_date DATE DEFAULT NULL COMMENT '消费/选课日期',
  amount DECIMAL(8,2) DEFAULT NULL COMMENT '金额（课程可为空）',
  proof_image VARCHAR(255) DEFAULT NULL COMMENT '凭证截图路径（仅审核员/管理员可读）',
  image_hash CHAR(32) DEFAULT NULL COMMENT '凭证截图 SHA-256 前32位',
  fingerprint CHAR(32) DEFAULT NULL COMMENT '凭证指纹：sha256(target_type|target_id|proof_no|consume_date|amount|image_hash) 前32位',
  precheck_score TINYINT NOT NULL DEFAULT 0 COMMENT '预审风险分 0-100',
  precheck_result VARCHAR(12) NOT NULL DEFAULT 'MANUAL' COMMENT '预审结果：AUTO_PASS/MANUAL/REJECT',
  precheck_reason VARCHAR(255) DEFAULT NULL COMMENT '预审命中原因',
  remark VARCHAR(255) DEFAULT NULL COMMENT '备注',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待核实 1已通过 2已驳回 3已撤销',
  reject_reason VARCHAR(255) DEFAULT NULL COMMENT '驳回原因',
  handled_by BIGINT DEFAULT NULL COMMENT '处理人（审核员/管理员）',
  handle_time DATETIME DEFAULT NULL COMMENT '处理时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_proof_user_target (user_id, target_type, target_id),
  KEY idx_proof_status (status),
  KEY idx_proof_target (target_type, target_id),
  KEY idx_proof_no (target_type, target_id, proof_no),
  UNIQUE KEY uk_proof_fingerprint (fingerprint),
  KEY idx_proof_precheck (precheck_result, precheck_score),
  CONSTRAINT fk_proof_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_proof_target CHECK (target_type IN ('COURSE','DISH')),
  CONSTRAINT chk_proof_status CHECK (status IN (0,1,2,3)),
  CONSTRAINT chk_proof_precheck CHECK (precheck_result IN ('AUTO_PASS','MANUAL','REJECT')),
  CONSTRAINT chk_proof_risk CHECK (precheck_score BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='购买凭证';

-- 8. 课程评价（学生四维评分；教师/商家为无评分文字评论）
CREATE TABLE IF NOT EXISTS course_review (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '评价主键',
  course_id BIGINT NOT NULL COMMENT '课程 id',
  user_id BIGINT NOT NULL COMMENT '作者 id',
  proof_id BIGINT DEFAULT NULL COMMENT '凭证 id（学生评价与非关联方凭证评论必填；关联方评论为空）',
  author_type VARCHAR(10) NOT NULL DEFAULT 'STUDENT' COMMENT 'STUDENT/TEACHER/MERCHANT',
  is_related TINYINT NOT NULL DEFAULT 0 COMMENT '1=关联对象评论（教师/商家） 0=普通',
  score_give TINYINT DEFAULT NULL COMMENT '给分 1-5（仅学生）',
  score_work TINYINT DEFAULT NULL COMMENT '作业量 1-5（仅学生）',
  score_call TINYINT DEFAULT NULL COMMENT '点名 1-5（仅学生）',
  score_gain TINYINT DEFAULT NULL COMMENT '收获 1-5（仅学生）',
  content VARCHAR(1000) NOT NULL COMMENT '评价正文',
  tags VARCHAR(200) DEFAULT NULL COMMENT '标签，逗号分隔 tag.name',
  is_anonymous TINYINT NOT NULL DEFAULT 0 COMMENT '1匿名（仅学生）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1已发布 2已驳回 3已隐藏 4已删除',
  like_count INT NOT NULL DEFAULT 0 COMMENT '点赞数',
  is_pinned TINYINT NOT NULL DEFAULT 0 COMMENT '1置顶',
  pinned_by BIGINT DEFAULT NULL COMMENT '置顶操作人',
  pinned_at DATETIME DEFAULT NULL COMMENT '置顶时间',
  weight DECIMAL(4,3) NOT NULL DEFAULT 1.000 COMMENT '可信权重 0.250-1.150（TrustRank）',
  is_anomaly TINYINT NOT NULL DEFAULT 0 COMMENT '1=异常降权',
  anomaly_reason VARCHAR(120) DEFAULT NULL COMMENT '异常原因：LOW_EFFORT/REPEAT_BURST/COLLUSION…',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_course_review_user (course_id, user_id),
  KEY idx_cr_status (status),
  KEY idx_cr_pinned (is_pinned),
  CONSTRAINT fk_cr_course FOREIGN KEY (course_id) REFERENCES course (id),
  CONSTRAINT fk_cr_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_cr_proof FOREIGN KEY (proof_id) REFERENCES purchase_proof (id),
  CONSTRAINT chk_cr_author CHECK (author_type IN ('STUDENT','TEACHER','MERCHANT')),
  CONSTRAINT chk_cr_status CHECK (status IN (0,1,2,3,4)),
  CONSTRAINT chk_cr_anon CHECK (is_anonymous IN (0,1)),
  CONSTRAINT chk_cr_anomaly CHECK (is_anomaly IN (0,1)),
  CONSTRAINT chk_cr_weight CHECK (weight BETWEEN 0 AND 2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程评价/关联方评论';

-- 9. 菜品评价（学生三维评分；教师/商家为无评分文字评论）
CREATE TABLE IF NOT EXISTS dish_review (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '评价主键',
  dish_id BIGINT NOT NULL COMMENT '菜品 id',
  user_id BIGINT NOT NULL COMMENT '作者 id',
  proof_id BIGINT DEFAULT NULL COMMENT '凭证 id（学生与非关联方凭证评论必填）',
  author_type VARCHAR(10) NOT NULL DEFAULT 'STUDENT' COMMENT 'STUDENT/TEACHER/MERCHANT',
  is_related TINYINT NOT NULL DEFAULT 0 COMMENT '1=关联对象评论 0=普通',
  score_taste TINYINT DEFAULT NULL COMMENT '口味 1-5（仅学生）',
  score_portion TINYINT DEFAULT NULL COMMENT '分量 1-5（仅学生）',
  score_value TINYINT DEFAULT NULL COMMENT '性价比 1-5（仅学生）',
  price_paid DECIMAL(6,2) DEFAULT NULL COMMENT '实付价格',
  content VARCHAR(1000) NOT NULL COMMENT '评价正文',
  tags VARCHAR(200) DEFAULT NULL COMMENT '标签，逗号分隔 tag.name',
  is_anonymous TINYINT NOT NULL DEFAULT 0 COMMENT '1匿名（仅学生）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1已发布 2已驳回 3已隐藏 4已删除',
  like_count INT NOT NULL DEFAULT 0 COMMENT '点赞数',
  is_pinned TINYINT NOT NULL DEFAULT 0 COMMENT '1置顶',
  pinned_by BIGINT DEFAULT NULL COMMENT '置顶操作人',
  pinned_at DATETIME DEFAULT NULL COMMENT '置顶时间',
  weight DECIMAL(4,3) NOT NULL DEFAULT 1.000 COMMENT '可信权重 0.250-1.150（TrustRank）',
  is_anomaly TINYINT NOT NULL DEFAULT 0 COMMENT '1=异常降权',
  anomaly_reason VARCHAR(120) DEFAULT NULL COMMENT '异常原因：LOW_EFFORT/REPEAT_BURST/COLLUSION…',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_dish_review_user (dish_id, user_id),
  KEY idx_dr_status (status),
  KEY idx_dr_pinned (is_pinned),
  CONSTRAINT fk_dr_dish FOREIGN KEY (dish_id) REFERENCES dish (id),
  CONSTRAINT fk_dr_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_dr_proof FOREIGN KEY (proof_id) REFERENCES purchase_proof (id),
  CONSTRAINT chk_dr_author CHECK (author_type IN ('STUDENT','TEACHER','MERCHANT')),
  CONSTRAINT chk_dr_status CHECK (status IN (0,1,2,3,4)),
  CONSTRAINT chk_dr_anon CHECK (is_anonymous IN (0,1)),
  CONSTRAINT chk_dr_anomaly CHECK (is_anomaly IN (0,1)),
  CONSTRAINT chk_dr_weight CHECK (weight BETWEEN 0 AND 2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜品评价/关联方评论';

-- 10. 追评与回复
CREATE TABLE IF NOT EXISTS review_reply (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  review_type VARCHAR(10) NOT NULL COMMENT 'COURSE / DISH',
  review_id BIGINT NOT NULL COMMENT '评价 id（逻辑外键）',
  user_id BIGINT NOT NULL COMMENT '作者',
  content VARCHAR(500) NOT NULL COMMENT '内容',
  is_append TINYINT NOT NULL DEFAULT 1 COMMENT '1追评 0回复',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1已发布 2已驳回 3已隐藏',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_reply_review (review_type, review_id),
  KEY idx_reply_user (user_id),
  CONSTRAINT fk_reply_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_reply_type CHECK (review_type IN ('COURSE','DISH')),
  CONSTRAINT chk_reply_status CHECK (status IN (0,1,2,3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='追评/回复';

-- 11. 点赞
CREATE TABLE IF NOT EXISTS review_like (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  review_type VARCHAR(10) NOT NULL COMMENT 'COURSE / DISH',
  review_id BIGINT NOT NULL COMMENT '评价 id（逻辑外键）',
  user_id BIGINT NOT NULL COMMENT '点赞人',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_like (review_type, review_id, user_id),
  KEY idx_like_user (user_id),
  CONSTRAINT fk_like_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_like_type CHECK (review_type IN ('COURSE','DISH'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='点赞';

-- 12. 举报与上诉
CREATE TABLE IF NOT EXISTS report (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  biz_type VARCHAR(10) NOT NULL COMMENT 'REPORT=举报 APPEAL=上诉',
  target_type VARCHAR(16) NOT NULL COMMENT 'COURSE_REVIEW / DISH_REVIEW / PROOF / CREDIT_LOG',
  target_id BIGINT NOT NULL COMMENT '目标 id（逻辑外键）',
  reporter_id BIGINT NOT NULL COMMENT '提交人（举报人或上诉人）',
  reason_type VARCHAR(30) NOT NULL COMMENT '理由类型',
  detail VARCHAR(1000) DEFAULT NULL COMMENT '补充说明',
  evidence VARCHAR(500) DEFAULT NULL COMMENT '核实材料说明（上诉用）',
  evidence_image VARCHAR(255) DEFAULT NULL COMMENT '核实材料截图（上诉用）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待处理 1成立 2不成立',
  handled_by BIGINT DEFAULT NULL COMMENT '处理人（审核员处理举报 / 管理员处理上诉）',
  handle_time DATETIME DEFAULT NULL COMMENT '处理时间',
  result VARCHAR(500) DEFAULT NULL COMMENT '处理结果说明',
  priority TINYINT NOT NULL DEFAULT 2 COMMENT '优先级：1高 2中 3低',
  due_at DATETIME DEFAULT NULL COMMENT 'SLA 到期时间',
  appeal_result TINYINT DEFAULT NULL COMMENT '复核结果：1维持原判 2改判通过 3发回重审',
  handler_note VARCHAR(255) DEFAULT NULL COMMENT '复核依据/处理备注',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  PRIMARY KEY (id),
  KEY idx_report_biz_status (biz_type, status),
  KEY idx_report_target (target_type, target_id),
  KEY idx_report_reporter (reporter_id),
  CONSTRAINT fk_report_reporter FOREIGN KEY (reporter_id) REFERENCES `user` (id),
  CONSTRAINT chk_report_biz CHECK (biz_type IN ('REPORT','APPEAL')),
  CONSTRAINT chk_report_target CHECK (target_type IN ('COURSE_REVIEW','DISH_REVIEW','PROOF','CREDIT_LOG','LOST_FOUND','SECOND_HAND','ACTIVITY')),
  CONSTRAINT chk_report_status CHECK (status IN (0,1,2)),
  CONSTRAINT chk_report_priority CHECK (priority IN (1,2,3)),
  CONSTRAINT chk_report_appeal CHECK (appeal_result IS NULL OR appeal_result IN (1,2,3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='举报与上诉';

-- 13. 标签字典（含用户自定义候选标签，采用次数达标后转正）
CREATE TABLE IF NOT EXISTS tag (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  name VARCHAR(30) NOT NULL COMMENT '标签名（2–8 字；同一 target_type 下归一后唯一）',
  target_type VARCHAR(10) NOT NULL COMMENT 'COURSE / DISH',
  source TINYINT NOT NULL DEFAULT 1 COMMENT '1管理员预置 2用户自定义',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '0候选（待转正） 1正式启用 2停用 3已合并',
  use_count INT NOT NULL DEFAULT 0 COMMENT '被采用次数：评价审核通过 +1，隐藏/删除 −1',
  created_by BIGINT DEFAULT NULL COMMENT '创建用户（自定义标签时记录）',
  promoted_at DATETIME DEFAULT NULL COMMENT '转正时间',
  sort INT NOT NULL DEFAULT 0 COMMENT '排序',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_tag (target_type, name),
  KEY idx_tag_status (target_type, status),
  KEY idx_tag_count (target_type, use_count),
  CONSTRAINT fk_tag_creator FOREIGN KEY (created_by) REFERENCES `user` (id),
  CONSTRAINT chk_tag_target CHECK (target_type IN ('COURSE','DISH')),
  CONSTRAINT chk_tag_source CHECK (source IN (1,2)),
  CONSTRAINT chk_tag_status CHECK (status IN (0,1,2,3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签字典（含候选标签）';

-- 14. 信誉分流水
CREATE TABLE IF NOT EXISTS credit_log (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id BIGINT NOT NULL COMMENT '用户',
  delta INT NOT NULL COMMENT '变动值（正加负减）',
  balance_after INT NOT NULL COMMENT '变动后余额',
  reason VARCHAR(100) NOT NULL COMMENT '原因',
  ref_type VARCHAR(20) DEFAULT NULL COMMENT '关联业务类型：REVIEW/PROOF/REPORT/APPEAL/MONTHLY/LOST_FOUND/ACTIVITY',
  ref_id BIGINT DEFAULT NULL COMMENT '关联业务 id',
  operator_id BIGINT DEFAULT NULL COMMENT '操作人（系统自动为空）',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '时间',
  PRIMARY KEY (id),
  KEY idx_credit_user (user_id),
  CONSTRAINT fk_credit_user FOREIGN KEY (user_id) REFERENCES `user` (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='信誉分流水';

-- 15. 操作日志
CREATE TABLE IF NOT EXISTS operation_log (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  operator_id BIGINT DEFAULT NULL COMMENT '操作人（系统为空）',
  action VARCHAR(50) NOT NULL COMMENT '动作：LOGIN/AUDIT_PROOF/AUDIT_REVIEW/PIN/APPEAL_HANDLE/CREDIT_ADJUST/AI_QUERY…',
  target_type VARCHAR(30) DEFAULT NULL COMMENT '目标类型',
  target_id BIGINT DEFAULT NULL COMMENT '目标 id',
  detail VARCHAR(500) DEFAULT NULL COMMENT '详情',
  ip VARCHAR(45) DEFAULT NULL COMMENT '来源 IP',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '时间',
  PRIMARY KEY (id),
  KEY idx_op_time (created_at),
  KEY idx_op_operator (operator_id),
  KEY idx_op_action (action)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志';

-- ============================================================
-- V2.0 新增表（16–23）：M3 榜单快照 + M4 生活服务 + M5 资讯 + M6 消息
-- ============================================================

-- 16. 榜单快照（M3 / M8：后台重算后生成，前台榜单只读最近快照）
CREATE TABLE IF NOT EXISTS rank_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  period VARCHAR(12) NOT NULL COMMENT '周期：WEEK/MONTH/TERM/ALL',
  target_type VARCHAR(10) NOT NULL COMMENT '对象类型：COURSE/DISH/VENDOR（VENDOR 含窗口与店铺）',
  target_id BIGINT NOT NULL COMMENT '对象 id（逻辑外键）',
  rank_no INT NOT NULL COMMENT '名次',
  wr DECIMAL(6,3) NOT NULL COMMENT '贝叶斯加权分 WR',
  rw DECIMAL(6,3) NOT NULL COMMENT '加权均分 R_w',
  vw DECIMAL(8,3) NOT NULL COMMENT '有效权重数 v_w',
  review_cnt INT NOT NULL DEFAULT 0 COMMENT '评价条数',
  top_tag VARCHAR(60) DEFAULT NULL COMMENT '代表标签',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '快照生成时间',
  PRIMARY KEY (id),
  KEY idx_rank_query (period, target_type, rank_no),
  KEY idx_rank_target (period, target_type, target_id),
  CONSTRAINT chk_rank_period CHECK (period IN ('WEEK','MONTH','TERM','ALL')),
  CONSTRAINT chk_rank_target CHECK (target_type IN ('COURSE','DISH','VENDOR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='榜单快照';

-- 17. 消息通知（M6 消息中心；所有模块共用）
CREATE TABLE IF NOT EXISTS notification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id BIGINT NOT NULL COMMENT '接收用户',
  type VARCHAR(30) NOT NULL COMMENT '类型：AUDIT/RESULT/CLAIM/SIGNUP/REPLY/ANNOUNCE/CREDIT/SYSTEM',
  title VARCHAR(100) NOT NULL COMMENT '标题',
  content VARCHAR(500) DEFAULT NULL COMMENT '正文摘要',
  ref_type VARCHAR(30) DEFAULT NULL COMMENT '关联业务类型：REVIEW/PROOF/REPORT/LOST_FOUND/SECOND_HAND/ACTIVITY/ANNOUNCEMENT',
  ref_id BIGINT DEFAULT NULL COMMENT '关联业务 id（逻辑外键）',
  is_read TINYINT NOT NULL DEFAULT 0 COMMENT '0未读 1已读',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_notify_user (user_id, is_read, created_at),
  CONSTRAINT fk_notify_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_notify_read CHECK (is_read IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息通知';

-- 18. 失物招领（M4 生活服务）
CREATE TABLE IF NOT EXISTS lost_found (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id BIGINT NOT NULL COMMENT '发布人',
  title VARCHAR(100) NOT NULL COMMENT '标题（如：图书馆三楼捡到校园卡）',
  item_type VARCHAR(20) NOT NULL DEFAULT '其他' COMMENT '类型：证件/电子产品/书籍/生活用品/其他',
  description VARCHAR(1000) DEFAULT NULL COMMENT '描述',
  place VARCHAR(100) NOT NULL COMMENT '地点',
  found_time DATETIME DEFAULT NULL COMMENT '丢失/拾获时间',
  image VARCHAR(255) DEFAULT NULL COMMENT '图片路径（非 Web 目录，受控输出）',
  contact_hint VARCHAR(100) DEFAULT NULL COMMENT '联系提示（不明文展示手机号，如：站内认领后可见）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审 1展示中 2已认领 3已关闭 4已驳回',
  reject_reason VARCHAR(255) DEFAULT NULL COMMENT '驳回原因',
  handled_by BIGINT DEFAULT NULL COMMENT '审核人',
  handle_time DATETIME DEFAULT NULL COMMENT '审核时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_lf_status (status, created_at),
  KEY idx_lf_user (user_id),
  CONSTRAINT fk_lf_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_lf_status CHECK (status IN (0,1,2,3,4))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='失物招领';

-- 19. 失物认领申请（M4）
CREATE TABLE IF NOT EXISTS lost_found_claim (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  post_id BIGINT NOT NULL COMMENT '失物招领 id',
  user_id BIGINT NOT NULL COMMENT '认领申请人',
  message VARCHAR(500) DEFAULT NULL COMMENT '认领说明（物品特征、凭证说明）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待确认 1已确认 2已拒绝',
  handled_by BIGINT DEFAULT NULL COMMENT '确认人（失主/发布人）',
  handle_time DATETIME DEFAULT NULL COMMENT '处理时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_claim_post_user (post_id, user_id),
  KEY idx_claim_post (post_id, status),
  CONSTRAINT fk_claim_post FOREIGN KEY (post_id) REFERENCES lost_found (id),
  CONSTRAINT fk_claim_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_claim_status CHECK (status IN (0,1,2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='失物认领申请';

-- 20. 二手闲置（M4）
CREATE TABLE IF NOT EXISTS second_hand (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id BIGINT NOT NULL COMMENT '卖家',
  title VARCHAR(100) NOT NULL COMMENT '标题',
  category VARCHAR(20) NOT NULL DEFAULT '其他' COMMENT '分类：教材/电子/生活用品/出行/体育/其他',
  price DECIMAL(8,2) NOT NULL DEFAULT 0.00 COMMENT '价格（元）',
  condition_level VARCHAR(20) NOT NULL DEFAULT '九成新' COMMENT '成色：全新/九成新/八成新/六成新/其他',
  description VARCHAR(1000) DEFAULT NULL COMMENT '描述',
  image VARCHAR(255) DEFAULT NULL COMMENT '图片路径',
  contact_hint VARCHAR(100) DEFAULT NULL COMMENT '联系提示（站内留言/线下自提等）',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审 1在售 2已预定 3已售 4已下架 5已驳回',
  reject_reason VARCHAR(255) DEFAULT NULL COMMENT '驳回原因',
  handled_by BIGINT DEFAULT NULL COMMENT '审核人',
  handle_time DATETIME DEFAULT NULL COMMENT '审核时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_sh_status (status, created_at),
  KEY idx_sh_user (user_id),
  KEY idx_sh_category (category),
  CONSTRAINT fk_sh_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_sh_status CHECK (status IN (0,1,2,3,4,5)),
  CONSTRAINT chk_sh_price CHECK (price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='二手闲置';

-- 21. 校园活动（M4 活动报名 / M5 活动日历）
CREATE TABLE IF NOT EXISTS activity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  title VARCHAR(100) NOT NULL COMMENT '活动名称',
  type VARCHAR(20) NOT NULL DEFAULT 'OTHER' COMMENT '类型：LECTURE/CLUB/SPORT/VOLUNTEER/OTHER',
  organizer VARCHAR(100) NOT NULL COMMENT '主办方',
  start_time DATETIME NOT NULL COMMENT '开始时间',
  end_time DATETIME DEFAULT NULL COMMENT '结束时间',
  location VARCHAR(100) NOT NULL COMMENT '地点',
  capacity INT NOT NULL DEFAULT 0 COMMENT '名额上限（0=不限）',
  description VARCHAR(2000) DEFAULT NULL COMMENT '活动介绍',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审 1报名中 2已结束 3已取消 4已驳回',
  created_by BIGINT DEFAULT NULL COMMENT '发布人（管理员/审核员）',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_activity_status (status, start_time),
  CONSTRAINT fk_activity_creator FOREIGN KEY (created_by) REFERENCES `user` (id),
  CONSTRAINT chk_activity_status CHECK (status IN (0,1,2,3,4)),
  CONSTRAINT chk_activity_capacity CHECK (capacity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='校园活动';

-- 22. 活动报名（M4）
CREATE TABLE IF NOT EXISTS activity_signup (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  activity_id BIGINT NOT NULL COMMENT '活动 id',
  user_id BIGINT NOT NULL COMMENT '报名用户',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0已报名 1已取消 2已签到',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '报名时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_signup (activity_id, user_id),
  KEY idx_signup_user (user_id),
  CONSTRAINT fk_signup_activity FOREIGN KEY (activity_id) REFERENCES activity (id),
  CONSTRAINT fk_signup_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_signup_status CHECK (status IN (0,1,2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动报名';

-- 23. 公告通知（M5 资讯与活动中心）
CREATE TABLE IF NOT EXISTS announcement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  title VARCHAR(150) NOT NULL COMMENT '标题',
  category VARCHAR(20) NOT NULL DEFAULT '教务' COMMENT '分类：教务/后勤/活动/安全',
  content VARCHAR(3000) NOT NULL COMMENT '正文',
  is_pinned TINYINT NOT NULL DEFAULT 0 COMMENT '1置顶',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0草稿/待审 1已发布 2已下架',
  publish_at DATETIME DEFAULT NULL COMMENT '发布时间',
  created_by BIGINT DEFAULT NULL COMMENT '发布人',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_ann_status (status, is_pinned, publish_at),
  CONSTRAINT fk_ann_creator FOREIGN KEY (created_by) REFERENCES `user` (id),
  CONSTRAINT chk_ann_status CHECK (status IN (0,1,2)),
  CONSTRAINT chk_ann_pinned CHECK (is_pinned IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公告通知';
