# 组员 A 任务书：发现 / 搜索 / 推荐 / 食堂 / 贴吧（刘文浩 43）· V45

> **V45 口径（2026-12-18）**：原型已收敛为校园美食全链路，前台 18 屏 + 后台 11 屏 + 商家端 8 屏。你负责「发现与社区」这一段：门户、美食发现、搜索、推荐、食堂地图/本周菜单、食堂/窗口/菜品详情、食堂贴吧。课程模块与生活服务模块不在 V45 原型范围内，旧任务书已归档。
>
> 先读：`01-原型设计/V45-商家端与拼单版/原型说明-V45.md`、`00-需求规格说明书.md` V2.0、`00-状态机与页面流程图.md` V45 第 5/6/8 节、`接口清单.md` 餐饮与贴吧相关章节。

> 原则：跟着自己的 AI 一小步一小步写，AI 讲思路、给骨架和检查方法，代码由你自己敲、自己跑、自己验证。每完成一小步，回一句结果（成功或报错）。

## 1. 你负责的模块

| 编号 | 功能 | 页面 / 接口 |
|---|---|---|
| A1 | 平台门户首页展示：模块入口、热门菜品、贴吧热帖、榜单预览 | `GET /portal/home` · 01 平台门户首页 |
| A2 | 美食发现聚合：推荐、口碑、贴吧、本周菜单入口 | `GET /portal/discover` · 03 美食发现 |
| A3 | 搜索与筛选：关键词、食堂、价格、评分、口味标签 | `GET /portal/search` · 04 搜索与筛选 |
| A4 | 推荐中心：预算/口味/时段/目标四维推荐 + 推荐依据 | `GET /portal/recommendations` · 05 推荐中心 |
| A5 | 食堂地图：4 食堂、9 窗口店铺、本周菜单（按天/餐次） | `GET /portal/canteens`、`/portal/canteens/{id}/week-menu` · 06 食堂地图 |
| A6 | 食堂详情：窗口/店铺分区、就餐指数、食安公示 | `GET /portal/canteens/{id}` · 07 食堂详情 |
| A7 | 窗口/店铺详情：聚合评分与菜品列表 | `GET /portal/vendors/{id}` · 08 窗口/店铺详情 |
| A8 | 菜品详情：三维评分、营养信息、评价列表 | `GET /portal/dishes/{id}`、`/dishes/{id}/reviews` · 09 菜品详情 |
| A9 | 食堂贴吧：按食堂分区、吧内搜索、精华、帖子列表/详情 | `GET /portal/forum/boards`、`/portal/forum/posts`、`/portal/forum/posts/{id}` · 10 食堂贴吧 / 11 帖子详情 |
| A10 | 发帖 / 回复 / 点赞 / 举报 | `POST /portal/forum/posts`、`/posts/{id}/replies`、`/posts/{id}/like` · 10 / 11 |

> 公共部分（登录、Filter、统一 JSON、操作日志、凭证服务、评价审核后台、消息服务）由组长提供，你直接调用。
> 你只负责「发现与社区」；菜品评价、凭证、榜单计算、拼单、预约、商家端不在你这边实现，页面按钮链接到对应页面即可。

## 2. 你要写的文件（建议）

- `entity`: `Canteen.java`、`Vendor.java`、`Dish.java`、`ForumPost.java`、`ForumReply.java`
- `dto`: `HomeVO.java`、`DiscoverVO.java`、`CanteenDetailVO.java`、`DishVO.java`、`ForumPostVO.java`
- `dao`: `CanteenDao.java`、`VendorDao.java`、`DishDao.java`、`ForumPostDao.java`、`ForumReplyDao.java`
- `service`: `HomeService.java`、`CanteenService.java`、`DishService.java`、`SearchService.java`、`RecommendService.java`、`ForumService.java`
- `controller.portal`: `HomeServlet.java`、`DiscoverServlet.java`、`SearchServlet.java`、`RecommendServlet.java`、`CanteenServlet.java`、`VendorServlet.java`、`DishServlet.java`、`ForumServlet.java`、`ForumPostServlet.java`
- `webapp/WEB-INF/views/portal/`: `portal-home.jsp`、`discover.jsp`、`search.jsp`、`recommend.jsp`、`canteen-map.jsp`、`canteen-detail.jsp`、`vendor-detail.jsp`、`dish-detail.jsp`、`forum.jsp`、`forum-post.jsp`
- `webapp/static/js/`: `home.js`、`discover.js`、`search.js`、`recommend.js`、`canteen.js`、`dish.js`、`forum.js`

包名：`com.campus`（`com.campus.controller.portal` 等）；统一 `Result`/`PageResult`/`JsonUtil` 用组长给的。

## 3. 关键业务规则（必须落实）

1. **公开浏览**：01 / 03–11 游客可看；只显示 `status=1` 已发布内容；帖子隐藏/审核中不返回。
2. **搜索**：关键词匹配食堂名、窗口/店铺名、菜品名、贴吧标题；支持食堂、价格区间、评分、口味标签筛选；空结果返回友好文案。
3. **推荐**：按预算（10 元内 / 10–15 / 15 以上）、口味（肉 / 重口 / 清淡 / 面食 / 饮品）、时段（早/午/晚/夜宵）、目标（吃饱/减脂/解馋/暖胃）四维过滤，再按时段与目标排序；返回 `reason` 推荐依据。
4. **本周菜单**：按 `day`（周一–周日）与 `meal`（早餐/午餐/晚餐/夜宵）返回菜品；「想吃」只记录当前登录学生。
5. **食堂详情**：窗口/店铺按 `floor` 排序；就餐指数、排队时间、空座数与食安公示为只读聚合。
6. **贴吧**：按食堂分区；吧内搜索支持标题/正文/作者/标签；精华帖标记；发帖先审后发；回复需登录，禁止联系方式。
7. **脱敏**：帖子/回复不返回学号、手机号、真实姓名；匿名帖只显示「匿名同学」；永不返回 `user_id`。
8. **越权**：未登录发帖/回复 401；非作者编辑/删除 403；吧务操作仅 REVIEWER/ADMIN 后台。

## 4. 页面验收（DoD）

- 01 门户：模块入口、热门菜品、贴吧热帖、榜单预览正常渲染；
- 03 美食发现：推荐、口碑、贴吧、本周菜单入口可跳转；
- 04 搜索：关键词 + 食堂/价格/评分/口味筛选组合生效，分页正常；
- 05 推荐：四维选项切换后推荐结果与依据同步变化；
- 06 食堂地图：4 个食堂标记联动卡片，本周菜单按天/餐次切换；
- 07 食堂详情：窗口/店铺分区、就餐指数、食安公示正常；
- 08 窗口/店铺详情：菜品列表与评分正确；
- 09 菜品详情：三维分、营养信息、评价列表正确（评价数据由组员 B 提供）；
- 10 / 11 贴吧：吧内搜索、精华筛选、发帖、回复、点赞、举报可用；
- `mvn -q compile` 通过，提交 PR 给组长评审。

## 5. 实施步骤（每次只做一小步，做完回我结果）

1. 读 `schema.sql` 的 `canteen`、`vendor`、`dish`、`tag` 与 `接口清单.md` 餐饮/搜索章节；
2. 写 `Canteen` / `Vendor` / `Dish` 实体与 `CanteenDao.findList/findById`、`DishDao.findByVendor`；
3. 写 `CanteenServlet` 列表/详情 + `canteen-map.jsp`；
4. 写 `VendorServlet`、`DishServlet` 与详情 JSP；
5. 写 `SearchServlet` + 搜索页筛选；
6. 写 `RecommendService` + 推荐页四维选项与推荐依据；
7. 写 `ForumPostDao/ForumReplyDao` + 贴吧列表/详情/发帖/回复；
8. 自测（对照《测试用例与验收清单.md》餐饮/贴吧部分），提交 PR。

## 6. 与 V45 原型的页面映射

| 原型页面 | 你负责的接口/页面 |
|---|---|
| 01 平台门户首页 | `HomeServlet` / `portal-home.jsp` |
| 03 美食发现 | `DiscoverServlet` / `discover.jsp` |
| 04 搜索与筛选 | `SearchServlet` / `search.jsp` |
| 05 推荐中心 | `RecommendServlet` / `recommend.jsp` |
| 06 食堂地图 | `CanteenServlet` 列表 + `canteen-map.jsp` |
| 07 食堂详情 | `CanteenServlet` 详情 + `canteen-detail.jsp` |
| 08 窗口/店铺详情 | `VendorServlet` / `vendor-detail.jsp` |
| 09 菜品详情 | `DishServlet` / `dish-detail.jsp` |
| 10 食堂贴吧 | `ForumServlet` / `forum.jsp` |
| 11 帖子详情 | `ForumPostServlet` / `forum-post.jsp` |
