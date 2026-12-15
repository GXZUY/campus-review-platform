# 组员 B 任务书：餐饮与门户模块（朱俊颖 17）

> 原则：跟着自己的 AI 一小步一小步写，AI 讲思路、给骨架和检查方法，代码由你自己敲、自己跑、自己验证。每完成一小步，回一句结果（成功或报错）。

## 1. 你负责的模块
餐饮域（食堂 → 窗口/店铺 → 菜品）+ 首页/榜单/搜索/个人中心展示：

| 编号 | 功能 | 页面/接口 |
|---|---|---|
| B1 | 首页数据（榜单预览、最新评价、统计角标） | `GET /portal/home` · 01 首页 |
| B2 | 食堂列表 | `GET /portal/canteens` · 05 食堂列表 |
| B3 | 食堂详情（窗口/店铺两分区，按楼层） | `GET /portal/canteens/{id}` · 06 食堂详情 |
| B4 | 窗口/店铺详情（菜品列表 + 综合评分） | `GET /portal/vendors/{id}` · 07 经营点详情 |
| B5 | 菜品详情（三维均分）与评价列表 | `GET /portal/dishes/{id}`、`/dishes/{id}/reviews` · 08 菜品详情 |
| B6 | 学生发布菜品评价（三维 1–5、实付价、正文、标签≤3、匿名） | `POST /portal/dish-reviews` · 10 发布评价 |
| B7 | 商家关联方评论（关联店铺/窗口下的菜品，无评分、免凭证） | `POST /portal/dishes/{id}/related-comment` · 08 |
| B8 | 榜单（课程/菜品/窗口/店铺；周/月/全部；贝叶斯平均） | `GET /portal/rankings` · 11 榜单 |
| B9 | 搜索、标签字典 | `GET /portal/search`、`GET /portal/tags` |
| B10 | 个人中心展示（我的凭证/评价/举报上诉/信誉分与流水） | `GET /portal/me/**` · 12 个人中心 |

> 公共部分（登录、Filter、统一 JSON、操作日志、凭证服务、追评/点赞/编辑/删除/置顶、审核后台）由组长提供。追评/点赞/编辑/删除/置顶统一走 `/portal/reviews/{type}/{id}/**`，属于组长公共模块，你只需在页面放按钮链接。

## 2. 你要写的文件（建议）
- `entity`: `Canteen.java`、`Vendor.java`、`Dish.java`、`DishReview.java`
- `dto`: `DishDetailVO.java`、`DishReviewVO.java`、`DishReviewRequest.java`、`RankingItemVO.java`
- `dao`: `CanteenDao.java`、`VendorDao.java`、`DishDao.java`、`DishReviewDao.java`
- `service`: `CanteenService.java`、`DishService.java`、`DishReviewService.java`、`RankingService.java`、`ProfileQueryService.java`
- `controller.portal`: `HomeServlet.java`、`CanteenServlet.java`、`VendorServlet.java`、`DishServlet.java`、`DishReviewServlet.java`、`DishRelatedCommentServlet.java`、`RankingServlet.java`、`SearchServlet.java`、`TagServlet.java`、`MePageServlet.java`
- `webapp/WEB-INF/views/portal/`: `home.jsp`、`canteen-list.jsp`、`canteen-detail.jsp`、`vendor-detail.jsp`、`dish-detail.jsp`、`ranking.jsp`、`me.jsp`
- `webapp/static/js/`: `home.js`、`dish.js`、`profile.js`

包名：`com.campus`；统一 `Result`/`PageResult`/`JsonUtil` 用组长给的。

## 3. 关键业务规则（必须落实）
1. **餐饮层级**：`canteen → vendor(canteen_id 必填, vendor_type 1窗口/2店铺) → dish(vendor_id)`；食堂详情按 `floor` 排序分「窗口」「店铺」两区；同名菜在不同窗口是独立 dish。
2. **菜品评价（学生）**：
   - 登录 + STUDENT；有该 `dish` 的 `purchase_proof.status=1`（`ProofService.hasApproved(userId, "DISH", dishId)`）；
   - 信誉分 <40 → 403「信誉度过低，暂不能评论」；
   - 三维 1–5；`price_paid` 可空（≥0）；正文 10–1000；标签 ≤3（DISH 字典）；匿名仅学生；
   - 同一 `(dish_id,user_id)` 重复 → 409；新评价 `status=0`；每日限次 ≤5；写操作日志。
3. **商家关联方评论**：
   - 仅 `role=MERCHANT` 且 `user.vendor_id = dish.vendor_id`（或该 dish 所属 vendor）；否则 403「关联对象外无权限」；
   - 无评分、`proof_id=NULL`、`is_related=1`、`is_anonymous=0`、`author_type=MERCHANT`、`status=0`；
   - 同一商家同一菜品仅一条（唯一键 `(dish_id,user_id)`）。
4. **榜单**（重点）：
   - 只统计 `author_type='STUDENT'`、`status=1` 的评价；课程/菜品综合分 = 维度均值 R；
   - 资格线 `v ≥ 5`；`WR = (v/(v+m))×R + (m/(v+m))×C`，m=5，C=全站（同类型）学生已发布评价的均值；
   - 周期：WEEK / MONTH / ALL（自然周/自然月，北京时间，按评价 `created_at` 过滤）；取前 10；
   - 窗口/店铺榜 = 其旗下菜品学生评价的聚合（按评价计算）。
5. **VO 脱敏**：与课程一致——匿名/游客/教师/商家只看到「匿名同学」+信誉标签；认证学生看非匿名可见昵称+院系+年级+信誉等级；永不返回 student_no/真实姓名/user_id。
6. **搜索**：`keyword` 匹配课程名/课程号/教师名、菜品名；结果带来源（课程 / 食堂·窗口店铺·菜品）。

## 4. 页面验收（DoD）
- 01 首页、05 食堂列表、06 食堂详情、07 经营点详情、08 菜品详情、11 榜单、12 个人中心按《原型说明.md》正常渲染；
- 食堂详情能看到窗口/店铺两分区；经营点详情列出菜品；菜品详情三维分正确；
- 发布菜品评价成功且违规用例（未核实/低信誉/教师打分/重复）返回正确错误；
- 榜单准入与公式计算正确（可用 seed 数据核对 CS101 / MA101 / 红烧肉 / 珍珠奶茶 的排名）；
- `mvn -q compile` 通过，提交 PR 给组长评审。

## 5. 实施步骤（每次只做一小步，做完回我结果）
1. 读 `schema.sql` 的 `canteen`/`vendor`/`dish`/`dish_review` 与 `接口清单.md` §4–5；
2. 写实体与 `CanteenDao/VendorDao/DishDao`，先跑通食堂列表/详情查询；
3. 写 `DishServlet` 详情 + 评价列表；
4. 写 `DishReviewServlet` POST（校验 → 插入 → 日志）；
5. 写商家关联方评论；
6. 写 `RankingService` + 榜单页（先 ALL 周期，再 WEEK/MONTH）；
7. 写 `HomeServlet`/`SearchServlet`/`TagServlet` 与 `me.jsp` 展示；
8. 自测（对照《测试用例与验收清单.md》餐饮/榜单部分），提交 PR。
