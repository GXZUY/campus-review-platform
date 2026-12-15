-- ============================================================
-- 校园避雷针 · 演示数据（seed-demo.sql）
-- 先执行 schema.sql；本脚本使用固定 id，重复执行前请 DROP DATABASE campus_review 重建。
-- 演示账号（密码均为 123456，PBKDF2-HMAC-SHA256 加盐）：
--   admin(管理员) / reviewer(审核员) / xiaoming(学生100) / xiaohong(学生55 信誉较低)
--   xiaogang(学生30 信誉过低) / teacher01(教师·计算机学院) / merchant01(商家·一食堂奶茶店)
--   xiaoli/xiaozhang/xiaowang/xiaochen/xiaolin(学生) / teacher02(待审核教师)
-- ============================================================
USE campus_review;
SET NAMES utf8mb4;

-- 1. 用户
INSERT INTO `user` (id, username, password_hash, salt, nickname, role_code, student_no, college, major, grade, teacher_id, vendor_id, verify_status, credit_score, status) VALUES
(1, 'admin', 'ePXnO0Lh/Nz3VZSFTljClKV5Kz5SFXbZampJHQG+ePo=', 'uPiXmBKcsJlo4+QKu5y0mw==', '管理员', 'ADMIN', NULL, NULL, NULL, NULL, NULL, NULL, 1, 100, 1),
(2, 'reviewer', 'fSzs6x8annhNAix5iP5sHQFO9AmivkEy2MMT5eYq+KU=', 'dbDsvfY/3krGoHsPfIqOGw==', '审核员小周', 'REVIEWER', NULL, NULL, NULL, NULL, NULL, NULL, 1, 100, 1),
(3, 'xiaoming', 'swfA/G/Wv33UBcWPUnsuLW6R3LwCbWmJ2SrX/VHCQqo=', '/IaBNi+GXzEBbEpHu1Blpg==', '小明', 'STUDENT', '2024010101', '计算机学院', '软件工程', '2024级', NULL, NULL, 1, 100, 1),
(4, 'xiaohong', 'kNsSSKoAZ1AAEN9gdLOiCHWp81srHykCLMzUnJQ9YtM=', 'rYIbm3Fqda9o0vXRr3bu3g==', '小红', 'STUDENT', '2024010102', '计算机学院', '软件工程', '2024级', NULL, NULL, 1, 55, 1),
(5, 'xiaogang', 'ch/T/RWNfIi31+Vg+od/smQ3IEbP8tiu0PAXa1lUC70=', 'CTnpkc9sfPOLI4C9dc7inA==', '小刚', 'STUDENT', '2024010103', '外国语学院', '英语', '2024级', NULL, NULL, 1, 30, 1),
(6, 'teacher01', '1UvhoHeOkcsoxSzyuZFYhB7zSwZZJnupf/xA8WkqWDk=', 'DykZIlVkfqr17nmqKq5UfQ==', '张老师', 'TEACHER', 'T1001', '计算机学院', '计算机科学与技术教研室', NULL, 1, NULL, 1, 100, 1),
(7, 'merchant01', 'TfGJXaO6UFufDziKWTtcdHq+S+90xTsRXgY0RI+1sqg=', 'G3uSPzm4OfZwJXEzlMvTiQ==', '奶茶店王姐', 'MERCHANT', NULL, '一食堂', '奶茶店', NULL, NULL, 3, 1, 100, 1),
(8, 'xiaoli', 'vesHQnp4kNpllx1tVTGzaDHBYR3MNcYhZL3cUOa9FHw=', '6tB1sO1LTU5wSbdWvSLuQA==', '小丽', 'STUDENT', '2024010104', '数学学院', '数学与应用数学', '2024级', NULL, NULL, 1, 88, 1),
(9, 'xiaozhang', 'TvIreod1M9AxuYkYCZPsbM4xyrwMx1+YFyr3J5ASays=', 'zj1YuUdbT29QyYqLgT3rgQ==', '小张', 'STUDENT', '2024010105', '计算机学院', '计算机科学与技术', '2024级', NULL, NULL, 1, 95, 1),
(10, 'xiaowang', 't66GJ7gbu/U5bExNV94Xy5PtF/HHYhaaI3RMn4nNkkc=', 'cYcB0qI9MiiWObnRil89+g==', '小王', 'STUDENT', '2024010106', '外国语学院', '英语', '2024级', NULL, NULL, 1, 72, 1),
(11, 'xiaochen', 'Zla8KCt16F9T42lKtBzFizgW+btrW+LN/FbuTe5qKyA=', 'P9Uny0jViAJxJdiD5hIdTg==', '小陈', 'STUDENT', '2024010107', '计算机学院', '软件工程', '2024级', NULL, NULL, 1, 81, 1),
(12, 'xiaolin', 'kcpD+DFi6vNAY1B/tML04fvqJsHNsGKJfeWsrs/FFS8=', 'mG66K9xRIUneO9Foofl0MA==', '小林', 'STUDENT', '2024010108', '数学学院', '统计学', '2024级', NULL, NULL, 1, 64, 1),
(13, 'teacher02', 'pJIkCg+L4NhE4ezZaaWDYQm9i93cWURch18PoWLsZ3A=', 'N2H9+J0VKpaAh8OaInjpNw==', '李老师（待审核）', 'TEACHER', 'T1002', '外国语学院', '大学英语教研室', NULL, NULL, NULL, 0, 100, 1);

-- 2. 教师档案
INSERT INTO teacher (id, name, title, college, description, status) VALUES
(1, '张伟', '教授', '计算机学院', '主讲数据结构、计算机网络、操作系统。', 1),
(2, '李娜', '副教授', '外国语学院', '主讲大学英语。', 1),
(3, '王强', '讲师', '数学学院', '主讲高等数学。', 1);

-- 3. 课程档案
INSERT INTO course (id, course_code, name, college, credit, teacher_id, term, category, description, status) VALUES
(1, 'CS101', '数据结构', '计算机学院', 3.0, 1, '2026-2027-1', '专业课', '线性表、树、图与排序查找基础。', 1),
(2, 'CS102', '计算机网络', '计算机学院', 3.5, 1, '2026-2027-1', '专业课', 'TCP/IP 协议栈与网络编程基础。', 1),
(3, 'EN201', '大学英语', '外国语学院', 2.0, 2, '2026-2027-1', '公共课', '听说读写综合训练。', 1),
(4, 'MA101', '高等数学', '数学学院', 4.0, 3, '2026-2027-1', '公共课', '极限、微分、积分与级数。', 1),
(5, 'CS103', '操作系统', '计算机学院', 3.5, 1, '2026-2027-1', '专业课', '进程、内存、文件系统与并发。', 1);

-- 4. 食堂
INSERT INTO canteen (id, name, campus, floors, location, description, status) VALUES
(1, '一食堂', '东区', 2, '东区生活区', '东区主食堂，一楼窗口+奶茶店，二楼自选。', 1),
(2, '二食堂', '西区', 2, '西区生活区', '西区主食堂，一楼盖饭窗口，二楼麻辣烫店。', 1);

-- 5. 经营点（食堂内的独立窗口 / 店铺）
INSERT INTO vendor (id, canteen_id, vendor_type, name, floor, position, category, description, status) VALUES
(1, 1, 1, '一楼 12 号窗口', 1, '一楼东侧', '自选', '热菜自选窗口', 1),
(2, 1, 1, '一楼 3 号窗口', 1, '一楼西侧', '面食', '面条水饺窗口', 1),
(3, 1, 2, '一楼奶茶店', 1, '一楼扶梯旁', '饮品', '现制奶茶果茶（店铺）', 1),
(4, 2, 2, '二楼麻辣烫店', 2, '二楼电梯口', '麻辣烫', '自选称重麻辣烫（店铺）', 1),
(5, 2, 1, '一楼 5 号窗口', 1, '一楼北侧', '盖饭', '盖浇饭窗口', 1);

-- 6. 菜品（挂 vendor_id；同名菜在不同窗口是两条独立记录）
INSERT INTO dish (id, vendor_id, name, price, category, description, status) VALUES
(1, 1, '红烧肉', 12.0, '热菜', '肥瘦相间，招牌菜。', 1),
(2, 1, '番茄炒蛋', 8.0, '热菜', '家常口味。', 1),
(3, 2, '牛肉面', 13.0, '面食', '手工拉面配卤牛肉。', 1),
(4, 2, '炸酱面', 11.0, '面食', '肉末炸酱配黄瓜丝。', 1),
(5, 3, '珍珠奶茶', 8.0, '饮品', '现煮珍珠，可选甜度冰量。', 1),
(6, 3, '杨枝甘露', 12.0, '饮品', '芒果西柚椰奶。', 1),
(7, 4, '自选麻辣烫', 15.0, '麻辣烫', '自选称重，微辣默认。', 1),
(8, 5, '鸡腿饭', 14.0, '盖饭', '卤鸡腿配时蔬。', 1);

-- 7. 标签字典（预置 + 用户自定义候选/已转正示例）
INSERT INTO tag (id, name, target_type, source, status, use_count, created_by, promoted_at, sort) VALUES
(1, '给分高', 'COURSE', 1, 1, 0, NULL, NULL, 1),
(2, '给分低', 'COURSE', 1, 1, 0, NULL, NULL, 2),
(3, '作业多', 'COURSE', 1, 1, 0, NULL, NULL, 3),
(4, '作业少', 'COURSE', 1, 1, 0, NULL, NULL, 4),
(5, '点名频繁', 'COURSE', 1, 1, 0, NULL, NULL, 5),
(6, '不点名', 'COURSE', 1, 1, 0, NULL, NULL, 6),
(7, '干货多', 'COURSE', 1, 1, 0, NULL, NULL, 7),
(8, '挂科难', 'COURSE', 1, 1, 0, NULL, NULL, 8),
(9, '有趣', 'COURSE', 1, 1, 0, NULL, NULL, 9),
(10, '好吃', 'DISH', 1, 1, 0, NULL, NULL, 10),
(11, '一般', 'DISH', 1, 1, 0, NULL, NULL, 11),
(12, '踩雷', 'DISH', 1, 1, 0, NULL, NULL, 12),
(13, '分量足', 'DISH', 1, 1, 0, NULL, NULL, 13),
(14, '分量少', 'DISH', 1, 1, 0, NULL, NULL, 14),
(15, '性价比高', 'DISH', 1, 1, 0, NULL, NULL, 15),
(16, '偏贵', 'DISH', 1, 1, 0, NULL, NULL, 16),
(17, '卫生好', 'DISH', 1, 1, 0, NULL, NULL, 17),
(18, '排队久', 'DISH', 1, 1, 0, NULL, NULL, 18),
(19, '服务好', 'DISH', 1, 1, 0, NULL, NULL, 19),
(20, '太咸', 'DISH', 1, 1, 0, NULL, NULL, 20),
(21, '讲课快', 'COURSE', 2, 0, 3, 12, NULL, 100),
(22, '考前划重点', 'COURSE', 2, 1, 6, 3, '2026-12-12 10:00:00', 101),
(23, '冰太多', 'DISH', 2, 0, 5, 9, NULL, 200);

-- 8. 购买凭证（0待核实 1已通过 2已驳回 3已撤销）
INSERT INTO purchase_proof (id, user_id, target_type, target_id, proof_no, consume_date, amount, proof_image, remark, status, reject_reason, handled_by, handle_time) VALUES
(1, 3, 'COURSE', 1, 'XK-2026-0001', '2026-09-10', NULL, NULL, '教务系统选课截图', 1, NULL, 2, '2026-09-11 10:00:00'),
(2, 8, 'COURSE', 1, 'XK-2026-0002', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:02:00'),
(3, 9, 'COURSE', 1, 'XK-2026-0003', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:04:00'),
(4, 10, 'COURSE', 1, 'XK-2026-0004', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:06:00'),
(5, 11, 'COURSE', 1, 'XK-2026-0005', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:08:00'),
(6, 12, 'COURSE', 1, 'XK-2026-0006', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:10:00'),
(7, 4, 'COURSE', 3, 'XK-2026-0010', '2026-09-10', NULL, NULL, NULL, 2, '学号不在该课程选课名单中', 2, '2026-09-11 10:12:00'),
(8, 3, 'DISH', 1, 'DD-20261210-101', '2026-12-10', 12.0, NULL, NULL, 1, NULL, 2, '2026-12-11 12:00:00'),
(9, 4, 'DISH', 1, 'DD-20261210-102', '2026-12-10', 12.0, NULL, NULL, 1, NULL, 2, '2026-12-11 12:02:00'),
(10, 8, 'DISH', 1, 'DD-20261210-103', '2026-12-10', 12.0, NULL, NULL, 1, NULL, 2, '2026-12-11 12:04:00'),
(11, 9, 'DISH', 1, 'DD-20261210-104', '2026-12-10', 12.0, NULL, NULL, 1, NULL, 2, '2026-12-11 12:06:00'),
(12, 10, 'DISH', 1, 'DD-20261210-105', '2026-12-10', 12.0, NULL, NULL, 1, NULL, 2, '2026-12-11 12:08:00'),
(13, 5, 'DISH', 2, 'DD-20261211-201', '2026-12-11', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-11 18:00:00'),
(14, 9, 'DISH', 3, 'DD-20261211-301', '2026-12-11', 13.0, NULL, '审核中示例', 0, NULL, NULL, NULL),
(15, 3, 'DISH', 5, 'DD-20261209-501', '2026-12-09', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-10 09:00:00'),
(16, 4, 'DISH', 5, 'DD-20261209-502', '2026-12-09', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-10 09:02:00'),
(17, 9, 'DISH', 5, 'DD-20261209-503', '2026-12-09', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-10 09:04:00'),
(18, 11, 'DISH', 5, 'DD-20261209-504', '2026-12-09', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-10 09:06:00'),
(19, 12, 'DISH', 5, 'DD-20261209-505', '2026-12-09', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-10 09:08:00'),
(20, 12, 'DISH', 2, 'DD-20261211-202', '2026-12-11', 8.0, NULL, NULL, 1, NULL, 2, '2026-12-11 18:02:00'),
(21, 3, 'COURSE', 4, 'XK-2026-0021', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:14:00'),
(22, 8, 'COURSE', 4, 'XK-2026-0022', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:16:00'),
(23, 9, 'COURSE', 4, 'XK-2026-0023', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:18:00'),
(24, 11, 'COURSE', 4, 'XK-2026-0024', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:20:00'),
(25, 12, 'COURSE', 4, 'XK-2026-0025', '2026-09-10', NULL, NULL, NULL, 1, NULL, 2, '2026-09-11 10:22:00');

-- 9. 课程评价（course_review）
INSERT INTO course_review (id, course_id, user_id, proof_id, author_type, is_related, score_give, score_work, score_call, score_gain, content, tags, is_anonymous, status, like_count, is_pinned, pinned_by, pinned_at, created_at) VALUES
(1, 1, 3, 1, 'STUDENT', 0, 5, 3, 2, 5, '老师讲得很清楚，作业认真做就能拿高分，考前会划重点。', '给分高,干货多', 0, 1, 18, 1, 6, '2026-12-12 09:00:00', '2026-12-11 20:15:00'),
(2, 1, 8, 2, 'STUDENT', 0, 4, 2, 3, 4, '作业不多，点名偶尔，适合基础薄弱的同学。', '作业少', 0, 1, 5, 0, NULL, NULL, '2026-12-11 21:30:00'),
(3, 1, 9, 3, 'STUDENT', 0, 5, 4, 3, 5, '内容扎实，实验课有意思，给分大方。', '给分高,有趣', 0, 1, 9, 0, NULL, NULL, '2026-12-12 10:20:00'),
(4, 1, 10, 4, 'STUDENT', 0, 3, 2, 1, 4, '每节课都点名，早八伤不起，但确实能学到东西。', '点名频繁', 0, 1, 1, 0, NULL, NULL, '2026-12-12 11:00:00'),
(5, 1, 11, 5, 'STUDENT', 0, 4, 3, 2, 5, '作业偏多但批改细致，推荐认真学。', '作业多', 0, 1, 3, 0, NULL, NULL, '2026-12-12 13:05:00'),
(6, 1, 12, 6, 'STUDENT', 0, 4, 3, 2, 4, '整体不错，建议提前预习链表和递归。', '干货多', 0, 0, 0, 0, NULL, NULL, '2026-12-13 09:40:00'),
(7, 1, 6, NULL, 'TEACHER', 1, NULL, NULL, NULL, NULL, '本课程每周有一次课堂小测，作业在课程平台提交，欢迎按真实体验评价。', NULL, 0, 1, 6, 0, NULL, NULL, '2026-12-12 08:30:00'),
(8, 4, 3, 21, 'STUDENT', 0, 3, 2, 4, 4, '高数上册微积分讲得细，作业量适中，不常点名。', '不点名', 0, 1, 6, 0, NULL, NULL, '2026-12-12 15:00:00'),
(9, 4, 8, 22, 'STUDENT', 0, 4, 3, 2, 4, '老师板书清楚，给分还可以。', '给分高', 0, 1, 4, 0, NULL, NULL, '2026-12-12 16:10:00'),
(10, 4, 9, 23, 'STUDENT', 0, 3, 4, 3, 3, '习题课有帮助，作业量偏大。', '作业多', 0, 1, 2, 0, NULL, NULL, '2026-12-12 17:20:00'),
(11, 4, 11, 24, 'STUDENT', 0, 4, 4, 2, 5, '汤老师很负责，答疑耐心。', '干货多', 0, 1, 7, 0, NULL, NULL, '2026-12-13 10:00:00'),
(12, 4, 12, 25, 'STUDENT', 0, 4, 3, 3, 4, '适合认真跟着学，考前复习提纲很有用。', NULL, 0, 1, 1, 0, NULL, NULL, '2026-12-13 11:20:00');

-- 10. 菜品评价（dish_review）
INSERT INTO dish_review (id, dish_id, user_id, proof_id, author_type, is_related, score_taste, score_portion, score_value, price_paid, content, tags, is_anonymous, status, like_count, is_pinned, pinned_by, pinned_at, created_at) VALUES
(1, 1, 3, 8, 'STUDENT', 0, 5, 4, 5, 12.0, '红烧肉肥瘦相间，12 块给得不少，推荐。', '好吃,分量足', 0, 1, 7, 0, NULL, NULL, '2026-12-11 12:10:00'),
(2, 1, 4, 9, 'STUDENT', 0, 4, 5, 4, 12.0, '味道不错，就是稍微有点油。', '好吃', 0, 1, 2, 0, NULL, NULL, '2026-12-11 12:20:00'),
(3, 1, 8, 10, 'STUDENT', 0, 5, 5, 4, 12.0, '肉挺多，配米饭很香。', '分量足', 0, 1, 4, 0, NULL, NULL, '2026-12-11 12:30:00'),
(4, 1, 9, 11, 'STUDENT', 0, 4, 4, 5, 12.0, '性价比高，下课来晚了要排队。', '性价比高,排队久', 0, 1, 1, 0, NULL, NULL, '2026-12-11 12:40:00'),
(5, 1, 10, 12, 'STUDENT', 0, 3, 4, 3, 12.0, '中规中矩，偶尔偏咸。', '太咸', 0, 1, 0, 0, NULL, NULL, '2026-12-11 12:50:00'),
(6, 5, 3, 15, 'STUDENT', 0, 5, 4, 5, 8.0, '珍珠 Q 弹，少糖刚好，性价比高。', '好吃,性价比高', 0, 1, 6, 0, NULL, NULL, '2026-12-10 15:10:00'),
(7, 5, 4, 16, 'STUDENT', 0, 4, 4, 4, 8.0, '味道稳定，甜度可选。', '好吃', 0, 1, 1, 0, NULL, NULL, '2026-12-10 15:30:00'),
(8, 5, 9, 17, 'STUDENT', 0, 5, 3, 4, 8.0, '好喝，就是冰块有点多。', '好吃', 0, 1, 2, 1, 7, '2026-12-12 09:30:00', '2026-12-11 18:20:00'),
(9, 5, 11, 18, 'STUDENT', 0, 4, 3, 4, 8.0, '排队有点久，味道在线。', '排队久', 0, 1, 0, 0, NULL, NULL, '2026-12-11 19:00:00'),
(10, 5, 12, 19, 'STUDENT', 0, 3, 3, 3, 8.0, '感觉偏贵，味道一般。', '偏贵,一般', 0, 1, 0, 0, NULL, NULL, '2026-12-11 19:20:00'),
(11, 5, 7, NULL, 'MERCHANT', 1, NULL, NULL, NULL, NULL, '本店珍珠奶茶每日现煮，少糖/去冰可在取餐时告知，欢迎反馈。', NULL, 0, 1, 5, 0, NULL, NULL, '2026-12-11 10:00:00'),
(12, 2, 12, 20, 'STUDENT', 0, 4, 3, 4, 8.0, '番茄炒蛋很下饭，就是分量一般。', '一般', 0, 0, 0, 0, NULL, NULL, '2026-12-13 12:00:00');

-- 11. 追评 / 回复
INSERT INTO review_reply (id, review_type, review_id, user_id, content, is_append, status, created_at) VALUES
(1, 'COURSE', 1, 3, '追评：期末给分和平时一致，确实不压分。', 1, 1, '2026-12-14 10:00:00');

-- 12. 点赞
INSERT INTO review_like (id, review_type, review_id, user_id, created_at) VALUES
(1, 'COURSE', 1, 8, '2026-12-12 12:00:00'),
(2, 'COURSE', 1, 9, '2026-12-12 12:00:00'),
(3, 'COURSE', 1, 10, '2026-12-12 12:00:00'),
(4, 'COURSE', 3, 3, '2026-12-12 12:00:00'),
(5, 'COURSE', 8, 9, '2026-12-12 12:00:00'),
(6, 'DISH', 1, 4, '2026-12-12 12:00:00'),
(7, 'DISH', 1, 8, '2026-12-12 12:00:00'),
(8, 'DISH', 6, 4, '2026-12-12 12:00:00'),
(9, 'DISH', 6, 9, '2026-12-12 12:00:00'),
(10, 'DISH', 8, 3, '2026-12-12 12:00:00');

-- 13. 举报 / 上诉
INSERT INTO report (id, biz_type, target_type, target_id, reporter_id, reason_type, detail, evidence, evidence_image, status, handled_by, handle_time, result, created_at) VALUES
(1, 'REPORT', 'COURSE_REVIEW', 4, 9, '人身攻击', '评价中出现对老师的讽刺挖苦，建议核实。', NULL, NULL, 0, NULL, NULL, NULL, '2026-12-12 14:00:00'),
(2, 'APPEAL', 'PROOF', 7, 4, '凭证被误判', '附件为教务系统选课截图，请复核。', '教务系统选课记录截图', NULL, 0, NULL, NULL, NULL, '2026-12-12 16:30:00');

-- 14. 信誉分流水
INSERT INTO credit_log (id, user_id, delta, balance_after, reason, ref_type, ref_id, operator_id, created_at) VALUES
(1, 4, -20, 80, '举报核实违规：评价用语不当', 'REVIEW', 4, 2, '2026-11-20 10:00:00'),
(2, 4, -5, 75, '评价审核驳回', 'REVIEW', 99, 2, '2026-11-28 11:00:00'),
(3, 4, -20, 55, '上传凭证信息不实', 'PROOF', 7, 1, '2026-12-05 09:00:00'),
(4, 5, -40, 60, '严重违规：辱骂他人', 'REVIEW', 88, 1, '2026-11-10 09:00:00'),
(5, 5, -20, 40, '伪造购买凭证', 'PROOF', 77, 1, '2026-11-18 09:00:00'),
(6, 5, -10, 30, '恶意举报', 'REPORT', 66, 1, '2026-11-25 09:00:00');

-- 15. 操作日志
INSERT INTO operation_log (id, operator_id, action, target_type, target_id, detail, ip, created_at) VALUES
(1, 2, 'AUDIT_PROOF', 'PROOF', 1, '通过课程凭证 XK-2026-0001', '127.0.0.1', '2026-09-11 10:00:00'),
(2, 2, 'AUDIT_PROOF', 'PROOF', 7, '驳回课程凭证：学号不在选课名单中', '127.0.0.1', '2026-09-11 10:12:00'),
(3, 2, 'AUDIT_REVIEW', 'COURSE_REVIEW', 1, '审核通过课程评价', '127.0.0.1', '2026-12-12 09:10:00'),
(4, 6, 'PIN', 'COURSE_REVIEW', 1, '置顶课程评价（关联教师）', '127.0.0.1', '2026-12-12 09:15:00'),
(5, 7, 'PIN', 'DISH_REVIEW', 8, '置顶菜品评价（关联商家）', '127.0.0.1', '2026-12-12 09:35:00'),
(6, 1, 'CREDIT_ADJUST', 'USER', 5, '人工调分：恶意举报 -10', '127.0.0.1', '2026-11-25 09:05:00');

-- 完
