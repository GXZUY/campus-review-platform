-- ============================================================
-- 校园智服 V2.0 · V1 → V2 增量迁移脚本（一次性执行）
-- 用法：mysql -uroot -p --default-character-set=utf8mb4 campus_review < migration-v2-校园智服.sql
-- 适用：已按 V1（15 表）初始化过的 campus_review 库；全新安装请直接执行 schema.sql + seed-demo.sql。
-- 内容：M3 增强字段（凭证预审 / 评价权重 / 举报复核）+ 8 张新表（16–23），原有数据保留。
-- ============================================================
SET NAMES utf8mb4;

-- 1) 凭证预审字段（ProofGuard）
ALTER TABLE purchase_proof
  ADD COLUMN image_hash CHAR(32) DEFAULT NULL COMMENT '凭证截图 SHA-256 前32位' AFTER proof_image,
  ADD COLUMN fingerprint CHAR(32) DEFAULT NULL COMMENT '凭证指纹（目标|编号|日期|金额|图哈希）' AFTER image_hash,
  ADD COLUMN precheck_score TINYINT NOT NULL DEFAULT 0 COMMENT '预审风险分 0-100' AFTER fingerprint,
  ADD COLUMN precheck_result VARCHAR(12) NOT NULL DEFAULT 'MANUAL' COMMENT '预审结果：AUTO_PASS/MANUAL/REJECT' AFTER precheck_score,
  ADD COLUMN precheck_reason VARCHAR(255) DEFAULT NULL COMMENT '预审命中原因' AFTER precheck_result,
  ADD UNIQUE KEY uk_proof_fingerprint (fingerprint),
  ADD KEY idx_proof_precheck (precheck_result, precheck_score),
  ADD CONSTRAINT chk_proof_precheck CHECK (precheck_result IN ('AUTO_PASS','MANUAL','REJECT')),
  ADD CONSTRAINT chk_proof_risk CHECK (precheck_score BETWEEN 0 AND 100);

-- 2) 评价可信权重（TrustRank）
ALTER TABLE course_review
  ADD COLUMN weight DECIMAL(4,3) NOT NULL DEFAULT 1.000 COMMENT '可信权重 0.250-1.150（TrustRank）' AFTER pinned_at,
  ADD COLUMN is_anomaly TINYINT NOT NULL DEFAULT 0 COMMENT '1=异常降权' AFTER weight,
  ADD COLUMN anomaly_reason VARCHAR(120) DEFAULT NULL COMMENT '异常原因：LOW_EFFORT/REPEAT_BURST/COLLUSION…' AFTER is_anomaly,
  ADD CONSTRAINT chk_cr_anomaly CHECK (is_anomaly IN (0,1)),
  ADD CONSTRAINT chk_cr_weight CHECK (weight BETWEEN 0 AND 2);

ALTER TABLE dish_review
  ADD COLUMN weight DECIMAL(4,3) NOT NULL DEFAULT 1.000 COMMENT '可信权重 0.250-1.150（TrustRank）' AFTER pinned_at,
  ADD COLUMN is_anomaly TINYINT NOT NULL DEFAULT 0 COMMENT '1=异常降权' AFTER weight,
  ADD COLUMN anomaly_reason VARCHAR(120) DEFAULT NULL COMMENT '异常原因：LOW_EFFORT/REPEAT_BURST/COLLUSION…' AFTER is_anomaly,
  ADD CONSTRAINT chk_dr_anomaly CHECK (is_anomaly IN (0,1)),
  ADD CONSTRAINT chk_dr_weight CHECK (weight BETWEEN 0 AND 2);

-- 3) 举报/复核治理字段（GovFlow）；target_type 扩展到生活服务对象
ALTER TABLE report
  ADD COLUMN priority TINYINT NOT NULL DEFAULT 2 COMMENT '优先级：1高 2中 3低' AFTER result,
  ADD COLUMN due_at DATETIME DEFAULT NULL COMMENT 'SLA 到期时间' AFTER priority,
  ADD COLUMN appeal_result TINYINT DEFAULT NULL COMMENT '复核结果：1维持原判 2改判通过 3发回重审' AFTER due_at,
  ADD COLUMN handler_note VARCHAR(255) DEFAULT NULL COMMENT '复核依据/处理备注' AFTER appeal_result,
  DROP CHECK chk_report_target,
  ADD CONSTRAINT chk_report_target CHECK (target_type IN ('COURSE_REVIEW','DISH_REVIEW','PROOF','CREDIT_LOG','LOST_FOUND','SECOND_HAND','ACTIVITY')),
  ADD CONSTRAINT chk_report_priority CHECK (priority IN (1,2,3)),
  ADD CONSTRAINT chk_report_appeal CHECK (appeal_result IS NULL OR appeal_result IN (1,2,3));

-- ============================================================
-- 新增表 16–23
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
