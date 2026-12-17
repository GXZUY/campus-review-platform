# 组员 B 任务书：凭证 / 评价 / 榜单 / 个人中心 / 消息 / 拼单 / 预约（朱俊颖 17）· V45

> **V45 口径（2026-12-18）**：原型已收敛为校园美食全链路，前台 18 屏 + 后台 11 屏 + 商家端 8 屏。你负责「评价与用户」这一段：提交凭证、发布评价/晒单、榜单、个人中心、消息中心、拼单大厅、预约取餐。原先的 M5 资讯活动不再进入 V45 原型，旧任务书已归档。
>
> 先读：`01-原型设计/V45-商家端与拼单版/原型说明-V45.md`、`00-需求规格说明书.md` V2.0、`00-状态机与页面流程图.md` V45 第 1–4 / 9–11 节、`接口清单.md` 凭证/评价/榜单/消息章节。

> 原则：跟着自己的 AI 一小步一小步写，AI 讲思路、给骨架和检查方法，代码由你自己敲、自己跑、自己验证。每完成一小步，回一句结果（成功或报错）。

## 1. 你负责的模块

| 编号 | 功能 | 页面 / 接口 |
|---|---|---|
| B1 | 提交购买凭证：食堂 → 窗口/店铺 → 菜品、编号、日期、金额、截图 | `POST /portal/proofs` · 12 提交购买凭证 |
| B2 | 发布菜品评价：三维（口味/分量/性价比）+ 实付价 + 标签 + 匿名 | `POST /portal/dish-reviews` · 13 发布评价/晒单 |
| B3 | 评价列表 / 点赞 / 举报 / 追评入口 | `GET /portal/dishes/{id}/reviews`、`POST /portal/reviews/**` · 09 / 13 |
| B4 | 榜单：菜品 / 窗口 / 店铺，周/月/全部，贝叶斯平均 | `GET /portal/rankings` · 14 榜单 |
| B5 | 个人中心：收藏、想吃、打卡、口味档案、凭证、评价、信誉 | `GET /portal/me/**` · 15 个人中心 |
| B6 | AI 助手入口：今天吃什么、排队、贴吧、拼单、凭证规则 | `GET /portal/ai/chat`（预留规则式） · 16 AI 助手 |
| B7 | 消息中心：互动 / 审核 / 拼单 / 系统，未读、筛选、全部已读 | `GET /portal/notifications`、`POST /portal/notifications/{id}/read`、`/read-all` · 17 消息中心 |
| B8 | 拼单大厅：列表、筛选、加入、发起、我的拼单 | `GET|POST /portal/group-buys`、`/group-buys/{id}/join`、`/leave` · 18 拼单大厅 |
| B9 | 预约取餐：时段容量、选择时段、取餐码、我的预约 | `GET /portal/reservations/slots`、`POST /portal/reservations`、`/reservations/{id}/cancel` · 18 预约取餐 |
| B10 | 评价/消息/拼单的站内通知联动 | `NotificationService` 调用（组长提供） |

> 公共部分（登录、Filter、统一 JSON、操作日志、凭证服务、评价审核后台、商家端接口）由组长提供。你只做前台评价与用户侧；后台审核与商家端不在你这边实现。

## 2. 你要写的文件（建议）

- `entity`: `PurchaseProof.java`、`DishReview.java`、`Notification.java`、`GroupBuy.java`、`GroupBuyMember.java`、`Reservation.java`
- `dto`: `ProofRequest.java`、`DishReviewRequest.java`、`RankingItemVO.java`、`NotificationVO.java`、`GroupBuyVO.java`、`ReservationVO.java`
- `dao`: `ProofDao.java`、`DishReviewDao.java`、`NotificationDao.java`、`GroupBuyDao.java`、`GroupBuyMemberDao.java`、`ReservationDao.java`
- `service`: `ProofService.java`、`DishReviewService.java`、`RankingService.java`、`ProfileService.java`、`NotificationService.java`、`GroupBuyService.java`、`ReservationService.java`
- `controller.portal`: `ProofServlet.java`、`DishReviewServlet.java`、`RankingServlet.java`、`MeServlet.java`、`NotificationServlet.java`、`GroupBuyServlet.java`、`ReservationServlet.java`
- `webapp/WEB-INF/views/portal/`: `proof.jsp`、`review-form.jsp`、`ranking.jsp`、`me.jsp`、`notifications.jsp`、`group-buy.jsp`、`reservation.jsp`
- `webapp/static/js/`: `proof.js`、`review.js`、`ranking.js`、`me.js`、`notifications.js`、`group-buy.js`、`reservation.js`

包名：`com.campus`；统一 `Result`/`PageResult`/`JsonUtil` 用组长给的。

## 3. 关键业务规则（必须落实）

1. **凭证**：同一用户同一菜品一条有效凭证；凭证号唯一；提交后 `status=0` 待核实；审核通过后可评价；驳回可重提；伪造凭证扣 20 分。
2. **评价**：必须 `ProofService.hasApproved(userId, "DISH", dishId)`；信誉分 <40 禁止；三维 1–5；正文 10–1000 字；标签 ≤3；匿名仅学生；先审后发；一人一菜一评，追评 ≤2 次。
3. **榜单**：只统计 `author_type='STUDENT'`、`status=1`；资格线 v ≥ 5；`WR = (v/(v+m))R + (m/(v+m))C`，m=5；周期 WEEK / MONTH / ALL；取前 10。
4. **消息**：只允许接收人读取/已读（非本人 403）；未读数用于红点；审核结果、帖子回复、拼单成团、食安更新分别写入 `notification`。
5. **拼单**：只能登录学生发起/加入；状态 `招募中 → 已成团 → 备餐中 → 可取餐 → 已完成`；满员自动成团；成团后 10 分钟内可退出；禁止联系方式；不代收钱、不垫付。
6. **预约取餐**：按 20 分钟时段放号，每时段容量上限；满号不可选；生成唯一取餐码；商家核销后 `已预约 → 已取餐`；不锁定菜品库存、不涉及支付。
7. **脱敏**：评价匿名/游客只显示「匿名同学」+ 信誉标签；永不返回学号、真实姓名、手机号、`user_id`。
8. **越权**：未登录提交凭证/评价 401；无凭证 403；信誉过低 403；重复评价 409；非本人消息已读 403；非发起人取消拼单 403。

## 4. 页面验收（DoD）

- 12 凭证：食堂 → 窗口 → 菜品三级联动；提交成功进入待核实；
- 13 评价：三维分、实付价、标签、匿名开关正常；未核实/低信誉/重复评价被拦截；
- 09 / 13 评价列表：置顶优先、分页、点赞、举报入口正常；
- 14 榜单：周/月/全部切换，贝叶斯公式与样本数正确；
- 15 个人中心：收藏、想吃、打卡、口味档案、凭证/评价/信誉流水；
- 17 消息中心：未读 3 → 筛选 → 点击已读 → 全部已读 0；
- 18 拼单：按食堂/类型筛选、加入拼单、发起拼单、满员成团；
- 18 预约：选时段、生成取餐码、取消预约；
- `mvn -q compile` 通过，提交 PR 给组长评审。

## 5. 实施步骤（每次只做一小步，做完回我结果）

1. 读 `schema.sql` 的 `purchase_proof`、`dish_review`、`notification` 与 `接口清单.md` 凭证/评价章节；
2. 写 `Proof` 实体 + `ProofDao/ProofService` + 12 凭证页；
3. 写 `DishReview` 实体 + 评价提交（先校验，再插入，最后日志）；
4. 写评价列表/点赞/举报与 13 评价页；
5. 写 `RankingService` + 14 榜单页（先 ALL，再 WEEK/MONTH）；
6. 写 15 个人中心聚合；
7. 写 `NotificationDao/NotificationService` + 17 消息中心；
8. 写 `GroupBuy` / `Reservation` 与 18 拼单/预约页；
9. 自测（对照《测试用例与验收清单.md》评价/消息/拼单部分），提交 PR。

## 6. 与 V45 原型的页面映射

| 原型页面 | 你负责的接口/页面 |
|---|---|
| 09 菜品详情（评价区） | `DishReviewServlet` 评价列表 |
| 12 提交购买凭证 | `ProofServlet` / `proof.jsp` |
| 13 发布评价 / 晒单 | `DishReviewServlet` / `review-form.jsp` |
| 14 榜单 | `RankingServlet` / `ranking.jsp` |
| 15 个人中心 | `MeServlet` / `me.jsp` |
| 16 AI 助手 | `AiServlet`（规则式，预留） |
| 17 消息中心 | `NotificationServlet` / `notifications.jsp` |
| 18 拼单大厅 / 预约取餐 | `GroupBuyServlet` / `ReservationServlet` |
