# 组员 A 任务书：课程模块（刘文浩 43）

> 原则：跟着自己的 AI 一小步一小步写，AI 讲思路、给骨架和检查方法，代码由你自己敲、自己跑、自己验证。每完成一小步，回一句结果（成功或报错）。

## 1. 你负责的模块
课程域全部只读页面 + 课程评价提交（学生四维）/ 教师关联方评论：

| 编号 | 功能 | 页面/接口 |
|---|---|---|
| A1 | 课程列表（学院/教师/标签/关键词/排序） | `GET /portal/courses` · 03 课程列表 |
| A2 | 课程详情（四维均分、样本数、凭证状态入口） | `GET /portal/courses/{id}` · 04 课程详情 |
| A3 | 课程评价列表（置顶优先、只显示已发布） | `GET /portal/courses/{id}/reviews` · 04 |
| A4 | 学生发布课程评价（四维 1–5、正文 10–1000、标签≤3、匿名） | `POST /portal/course-reviews` · 10 发布评价 |
| A5 | 教师关联方评论（关联课程、无评分、免凭证） | `POST /portal/courses/{id}/related-comment` · 04 |
| A6 | 课程标签筛选 / 教师筛选 | 同 A1 |

> 公共部分（登录、Filter、统一 JSON、操作日志、凭证服务、追评/点赞/编辑/删除/置顶、审核后台）由组长提供，你直接调用。
> 追评/点赞/编辑/删除/置顶统一走 `/portal/reviews/{type}/{id}/**`，属于组长公共模块，你不用实现，只需在页面上放按钮链接。

## 2. 你要写的文件（建议）
- `entity`: `Course.java`、`CourseReview.java`、`Teacher.java`（如组长未建）
- `dto`: `CourseDetailVO.java`、`CourseReviewVO.java`、`CourseReviewRequest.java`
- `dao`: `CourseDao.java`、`CourseReviewDao.java`
- `service`: `CourseService.java`、`CourseReviewService.java`
- `controller.portal`: `CourseServlet.java`（列表/详情/评价列表）、`CourseReviewServlet.java`（发布）、`CourseRelatedCommentServlet.java`
- `webapp/WEB-INF/views/portal/`: `course-list.jsp`、`course-detail.jsp`
- `webapp/static/js/`: `course.js`

包名：`com.campus`（`com.campus.controller.portal` 等）；统一 `Result`/`PageResult`/`JsonUtil` 用组长给的。

## 3. 关键业务规则（必须落实）
1. **列表/详情公开**：游客可看；只显示 `status=1` 已发布的评价；排序：置顶优先，再按最新/点赞。
2. **发布评价**（学生）：
   - 必须登录且角色 STUDENT；
   - 校验该用户在该课程有 `purchase_proof.status=1` 凭证（Service 调 `ProofService.hasApproved(userId, "COURSE", courseId)`），否则 403「请先提交购买凭证并核实」；
   - 信誉分 <40 → 403「信誉度过低，暂不能评论」；
   - 四维分数 1–5；正文 10–1000 字；标签 ≤3 且来自 `tag` 字典（COURSE）；匿名仅学生可选；
   - 同一 `(course_id,user_id)` 已存在 → 409「已评价过该对象」；
   - 新评价 `status=0` 待审核；每日评价/追评 ≤5 次；
   - 写 `operation_log`。
3. **教师关联方评论**：
   - 仅 `role=TEACHER` 且 `user.teacher_id = course.teacher_id`；否则 403「关联对象外无权限」；
   - 无评分、`proof_id=NULL`、`is_related=1`、`is_anonymous=0`、`author_type=TEACHER`；`status=0` 待审核；
   - 同一教师同一课程仅一条评论（唯一键 `(course_id,user_id)`），可编辑（走组长 `/portal/reviews/course/{id}` 编辑）。
4. **VO 脱敏**：
   - 学生评价匿名 或 查看者为游客/教师/商家 → 作者显示「匿名同学」或「认证学生」，不返回昵称/院系/年级/user_id；
   - 认证学生查看非匿名评价 → 昵称 + 院系 + 年级 + 信誉等级（良好/一般/较低/过低）；
   - 永不返回 student_no、真实姓名、手机号。
5. **均分计算**：只统计 `author_type='STUDENT'` 且 `status=1`；课程均分 = 四维各自均值；样本数 = 学生已发布评价数。

## 4. 页面验收（DoD）
- 03 课程列表：筛选条件组合生效、分页正常、空数据显示友好文案；
- 04 课程详情：均分/维度条正确；已发布评价列表；置顶在最前；「写评价」仅凭证已通过且有资格的学生可见；匿名/认证/教师评论徽标正确；
- 发布评价成功后列表出现（待审核内容仅作者可见或提示已提交）；
- 越权用例：未登录 302/401；未核实凭证 403；信誉过低 403；教师提交评分被拒；重复评价 409；
- 自己的代码 `mvn -q compile` 通过，并提交 PR 给组长评审。

## 5. 实施步骤（每次只做一小步，做完回我结果）
1. 读 `schema.sql` 的 `course`、`teacher`、`course_review`、`purchase_proof` 与 `接口清单.md` §3；
2. 写 `Course`/`CourseReview` 实体与 `CourseDao.findList/findById`；
3. 写 `CourseService` 列表查询 + 聚合均分；
4. 写 `CourseServlet` GET 列表 + 详情，JSP 渲染；
5. 写 `CourseReviewServlet` POST（先校验/插入，再补每日限次与日志）；
6. 写教师关联方评论；
7. 自测（对照《测试用例与验收清单.md》课程部分），提交 PR。
