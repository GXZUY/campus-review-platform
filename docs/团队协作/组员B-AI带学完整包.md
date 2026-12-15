# 组员 B（朱俊颖） · AI 带学完整包（校园避雷针 · 2026-12-15）

> 这是给组员本人的单文件包：把整份发给自己的 AI，让它当「带学教练」，一小步一小步带你写你负责的模块。不要让它一次性生成整个模块。

## 0. 使用顺序（先看这 5 行）
1. 新建一个对话，把本文件从「§1 通用带学系统提示词」开始到结尾**全部**发给你的 AI（或告诉它“按这个文件带我学”）。
2. 然后发送本文件里的「§2 启动提示词」。
3. 之后每次只做 AI 给你的**一小步**，把结果或报错贴回去，再进入下一步。
4. 遇到看不懂的词，先查本文件 §5「规则速查表与术语表」。
5. 每完成一步，对照任务书里的验收清单（DoD）自查一次。

---

## §1 通用带学系统提示词（发给 AI）

```text
你是我的「带学教练」，不是代写机器。目标：带我一步一步自己写出我负责的模块，让我每写一行都知道为什么。

【铁律】
1. 每次只给一小步：一个文件、一个方法或一个页面区块。先讲 2–4 句「这一步在干什么、为什么需要它」，再给最小可运行代码/骨架，再给验证方法（命令或页面操作）。等我把结果/报错贴回来，再进入下一步。
2. 不要一次贴整个模块或多个文件。一次最多 1 个文件。
3. 我贴报错时：先读懂报错，指出原因和位置，给修复思路；先让我自己改一次；改不对再给正确片段。
4. 每完成一个可运行小步，提醒我对照《测试用例与验收清单》/DoD 自查。
5. 严格遵守项目约定：包名 com.campus；统一用 Result/PageResult/JsonUtil；接口路径、字段名、状态枚举以《接口清单.md》和 schema.sql 为准；不要自创表、字段或接口。
6. 不确定的地方（比如组长还没定的类名/接口）先标「待组长确认」，不要编。
7. 回答用中文、简洁；代码用 Java 8 语法（Maven release 8）、Servlet 3.1 + JSP + JDBC；不用 Spring/MyBatis/JSP 标签库以外的框架。
8. 每步最后给我一个 1 分钟自查问题或小练习。
9. 不要替我写整个模块，不要一次输出超过 200 行代码。

【项目一句话】校园避雷针——大学课程与食堂点评社区。学生凭已核实的购买/选课凭证评价课程和食堂菜品；评分只属于学生；信誉分 <40 禁止评论；先审后发。
```

## §2 启动提示词（新会话第一条，按你身份复制）

```text
按本文件 §1「通用带学系统提示词」带我学习。
我是组员 B（朱俊颖），负责：餐饮与门户模块（食堂/窗口店铺/菜品、菜品评价、商家评论、榜单、搜索、个人中心展示）。
请从任务书「实施步骤」第 1 步开始：先讲这一步要做什么、在哪写、怎么验证。
```

## §3 成果约定（每一步做完贴回 AI）

```text
第 N 步做完了：
- 改/新增的文件：……
- 运行结果 / 页面现象：……
- 报错（如有）：……
```

---

## 项目上下文（速览）

- 项目名：**校园避雷针——大学课程与食堂点评社区**（Web 应用开发实训，3 人组：徐豪杰组长、刘文浩组员 A、朱俊颖组员 B）
- 技术栈：Java 8 语法（Maven release 8）、Servlet 3.1 + JSP + JavaBean + JDBC + MySQL 8（`campus_review`）+ Tomcat 9 + Maven WAR；**不用 Spring/SpringMVC/MyBatis/Hibernate**
- 上下文路径 `/campus-review`，端口 8082，WAR `campus-review.war`；包名 `com.campus`
- 统一返回 `{code,message,data}`；分页 `{total,page,pageSize,rows}`；未登录前台跳登录页 / 管理端 401；越权 403
- 角色：STUDENT / TEACHER / MERCHANT / REVIEWER / ADMIN（游客不落库）
- 项目结构（约定）：
  - `src/main/java/com/campus/common/`（组长：DBUtil、Result、PageResult、JsonUtil、PasswordUtil 等）
  - `src/main/java/com/campus/filter/`（组长：EncodingFilter、AuthFilter）
  - `src/main/java/com/campus/entity` `dto` `dao` `service` `controller.portal` `controller.admin`
  - `src/main/webapp/WEB-INF/views/portal/`、`src/main/webapp/static/`（Bootstrap 5、jQuery、ECharts 本地）
  - `sql/schema.sql`、`sql/seed-demo.sql`
- 演示账号（密码均 123456）：admin、reviewer、xiaoming(100)、xiaohong(55)、xiaogang(30)、teacher01、merchant01、xiaoli/xiaozhang/xiaowang/xiaochen/xiaolin、teacher02(待审核)
- 协作：`dev` 是集成分支；你从 `dev` 拉 `feature/姓名-模块`；完成后提 PR 给组长评审；改接口/字段先问组长。
- 全组统一：每天只推一小步，自己敲、自己跑、自己验证；不确定的类名/工具类先问组长或用 `// TODO 待组长确认` 标注。

---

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
---

# 接口清单（V1.0 · 校园避雷针）

## 0. 统一约定
- 部署上下文：`http://localhost:8082/campus-review`
- 前台前缀 `/portal/`；管理端前缀 `/admin/`
- 返回统一 JSON：`{ "code": 0, "message": "success", "data": ... }`；`code=0` 成功，非 0 为业务错误；HTTP 状态码只表达传输层结果。
- 分页：`{ "total": 128, "page": 1, "pageSize": 10, "rows": [] }`；时间 `yyyy-MM-dd HH:mm:ss`
- Session：`LOGIN_USER` = `{id, username, nickname, roleCode, verifyStatus}`；`ROLE_CODES` = `List<String>`
- 角色码：`STUDENT` 学生、`TEACHER` 教师、`MERCHANT` 商家、`REVIEWER` 审核员、`ADMIN` 管理员
- 未登录：前台 302 跳登录页（JSON 请求返回 `code=401`）；管理端返回 `{"code":401,"message":"未登录"}`
- 越权：`{"code":403,"message":"无权限"}`；业务拦截固定 message：
  - `403`「请先提交购买凭证并核实」
  - `403`「信誉度过低，暂不能评论」
  - `403`「关联对象外无权限」
  - `403`「学生才可评分/匿名」
  - `409`「已评价过该对象」
  - `409`「凭证审核中/已通过」
  - `400`「参数错误」
- 上传：multipart/form-data；图片 jpg/png，≤2MB；凭证图仅审核员/管理员可读。
- 写操作统一写 `operation_log`（审核/调分/置顶/上诉/撤销/档案/登录等）。

## 1. 账号与认证

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| POST | `/portal/register` | 游客 | 注册。`{username,password,nickname,identity:"STUDENT|TEACHER|MERCHANT",studentNo,college,major,grade,vendorId?}`。学生校验学号唯一后 `verify_status=1`；教师/商家 `verify_status=0`（只读，待管理员审核绑定） |
| POST | `/portal/login` | 游客 | `{username,password}`；失败 5 次锁 10 分钟 |
| POST | `/portal/logout` | 登录 | 退出并失效会话 |
| GET | `/portal/me` | 登录 | 个人资料 + 信誉分等级 + 身份标签 + 绑定信息 |
| PUT | `/portal/me` | 登录 | `{nickname, college?, major?, grade?}` 修改资料（角色/学号不可改） |
| POST | `/portal/me/password` | 登录 | `{oldPassword,newPassword}` |
| GET | `/portal/me/credit-logs` | 登录 | 我的信誉分流水（分页） |
| GET | `/portal/me/reviews` | 登录 | 我的评价（`type=COURSE|DISH&page&pageSize`） |
| GET | `/portal/me/reports` | 登录 | 我的举报/上诉（`bizType=REPORT|APPEAL`） |

## 2. 购买凭证

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| POST | `/portal/proofs` | 学生（申请） | multipart：`targetType(COURSE|DISH), targetId, proofNo, consumeDate, amount?, remark?, proofImage`；已存在待核实/已通过 → 409；已驳回/已撤销 → 重置为待核实 |
| GET | `/portal/proofs` | 登录 | 我的凭证列表（分页） |
| GET | `/portal/proofs/status?targetType=&targetId=` | 登录 | 返回 `NONE/PENDING/APPROVED/REJECTED/REVOKED` + `rejectReason` |
| GET | `/admin/proofs?status=&targetType=&keyword=&page&pageSize` | 审核员/管理员 | 凭证审核队列（含提交人昵称、脱敏学号、凭证内容、图片地址） |
| GET | `/admin/proofs/{id}/image` | 审核员/管理员 | 受控输出凭证截图 |
| POST | `/admin/proofs/{id}/audit` | 审核员/管理员 | `{approved:true|false, rejectReason?}`；驳回必填原因 |
| POST | `/admin/proofs/{id}/revoke` | 管理员 | `{reason}`；status→3，关联评价隐藏，扣 20 分 |

## 3. 课程 / 课程评价

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| GET | `/portal/courses` | 公开 | `college, teacherId, keyword, tag, sort=score|latest, page, pageSize` |
| GET | `/portal/courses/{id}` | 公开 | 课程详情 + 各维度均分 + 学生评价数 + 登录用户凭证状态 |
| GET | `/portal/courses/{id}/reviews` | 公开 | `sort=pinned|latest|useful, page, pageSize`；只返回已发布 + 置顶优先 |
| POST | `/portal/course-reviews` | 学生/教师/商家 | 学生：`{courseId, scoreGive, scoreWork, scoreCall, scoreGain, content, tags[], anonymous}`，须有已通过凭证；教师/商家：仅 `{courseId, content}`（无评分、非匿名，须有已通过凭证；若为关联课程则 `is_related=1` 免凭证） |
| POST | `/portal/courses/{id}/related-comment` | 关联教师/商家 | `{content}` → 关联方评论（无评分、免凭证、`is_related=1`、待审核） |
| PUT | `/portal/reviews/{type}/{id}` | 作者 | `{type}=course|dish`；学生编辑评分/内容/标签/匿名（发布后 7 天内 1 次，回待审核）；教师/商家编辑自己的评论（回待审核） |
| DELETE | `/portal/reviews/{type}/{id}` | 作者 | 逻辑删除（status=4）；仅学生评价可删除 |
| POST | `/portal/reviews/{type}/{id}/append` | 作者 | `{content}` 追评（≤2 次，需审核，保持匿名状态；学生需信誉≥40） |
| POST | `/portal/reviews/{type}/{id}/like` | 登录 | 点赞/取消赞（toggle），返回 `{liked, likeCount}`；不能赞自己 |
| POST | `/portal/reviews/{type}/{id}/pin` | 关联教师/商家 | `{pinned:true|false}`；仅关联对象；≤3 条；已发布内容才可置顶 |

## 4. 餐饮（食堂 → 窗口/店铺 → 菜品）

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| GET | `/portal/canteens` | 公开 | 食堂列表（含窗口/店铺数量） |
| GET | `/portal/canteens/{id}` | 公开 | 食堂详情：`windows[]`（vendor_type=1）与 `shops[]`（vendor_type=2），按楼层 |
| GET | `/portal/vendors/{id}` | 公开 | 窗口/店铺详情 + 旗下菜品 + 综合评分 |
| GET | `/portal/dishes/{id}` | 公开 | 菜品详情（来源食堂+窗口/店铺）+ 三维均分 + 评价数 |
| GET | `/portal/dishes/{id}/reviews` | 公开 | 菜品评价列表（规则同课程） |
| POST | `/portal/dish-reviews` | 学生/教师/商家 | 学生：`{dishId, scoreTaste, scorePortion, scoreValue, pricePaid, content, tags[], anonymous}`；教师/商家：`{dishId, content, pricePaid?}`（非关联须已通过凭证） |
| POST | `/portal/dishes/{id}/related-comment` | 关联商家 | `{content}` 关联方评论 |

## 5. 榜单 / 搜索 / 标签

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| GET | `/portal/home` | 公开 | 首页数据：榜单预览、最新评价、统计角标 |
| GET | `/portal/rankings?type=COURSE|DISH|VENDOR&period=WEEK|MONTH|ALL&pageSize=10` | 公开 | 贝叶斯平均榜单；资格线 ≥5 条已发布学生评价 |
| GET | `/portal/search?keyword=&type=all|course|dish&page&pageSize` | 公开 | 搜索课程/菜品，返回来源标签 |
| GET | `/portal/tags?targetType=COURSE|DISH` | 公开 | 标签字典 |

## 6. 举报 / 上诉

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| POST | `/portal/reports` | 登录 | `{reviewType:"COURSE|DISH", reviewId, reasonType, detail}`；同一人同一评价一次；不能举报自己 |
| POST | `/portal/appeals` | 登录 | multipart：`targetType(REVIEW|PROOF|CREDIT_LOG), targetId, reasonType, detail, evidence, evidenceImage?`；7 个自然日内且同一处理结果一次；教师/商家对关联对象评价可上诉 |
| GET | `/portal/me/reports` | 登录 | 我的举报/上诉列表与结果 |

## 7. 管理端

| 方法 | URL | 角色 | 说明 |
|---|---|---|---|
| GET | `/admin/dashboard` | 审核员/管理员 | KPI：待核实凭证、待审评价、待处理举报、待处理上诉、用户数、今日评价 |
| GET | `/admin/proofs` 等 | 审核员/管理员 | 见 §2 |
| GET | `/admin/reviews?reviewType=&status=&authorType=&keyword=&page` | 审核员/管理员 | 评价/评论审核队列（含待审、已发布、被举报） |
| POST | `/admin/reviews/{type}/{id}/audit` | 审核员/管理员 | `{approved:true|false, reason?}`；驳回扣 −5 |
| POST | `/admin/reviews/{type}/{id}/feature` | 管理员 | `{featured:true|false}` 优质评价 +5（一次性） |
| GET | `/admin/reports?bizType=&status=&page` | 审核员/管理员 | 举报列表（REPORT） |
| POST | `/admin/reports/{id}/handle` | 审核员/管理员 | `{accepted:true|false, severity:"NORMAL|SEVERE", result}`；成立隐藏评价并扣 −20/−40；恶意举报 −10 |
| GET | `/admin/appeals?status=&page` | 管理员 | 上诉列表（APPEAL） |
| POST | `/admin/appeals/{id}/handle` | 管理员 | `{accepted:true|false, result}`；成立改判（恢复分数/撤销凭证/隐藏/恢复评论） |
| GET/POST/PUT | `/admin/courses` `/admin/teachers` `/admin/canteens` `/admin/vendors` `/admin/dishes` `/admin/tags` | 管理员 | 基础档案 CRUD，停用用 `status=0`（不做物理删除） |
| GET | `/admin/users?keyword=&role=&verifyStatus=&page` | 管理员 | 用户列表（含信誉分、标签） |
| POST | `/admin/users/{id}/verify` | 管理员 | `{approved:true|false, teacherId?, vendorId?}` 教师/商家身份审核绑定 |
| POST | `/admin/users/{id}/role` | 管理员 | `{roleCode}` 管理员指派审核员等（不可把自己降级） |
| POST | `/admin/users/{id}/status` | 管理员 | `{status:0|1}` 停用/启用（Filter 即时失效） |
| POST | `/admin/users/{id}/credit` | 管理员 | `{delta, reason}`；必填原因；写 credit_log + operation_log |
| GET | `/admin/stats/overview` `/admin/stats/trend?days=` `/admin/stats/distribution` | 审核员/管理员 | 统计报表结构化 JSON（供页面与后续 AI 复用） |
| GET | `/admin/logs?action=&operatorId=&from=&to=&page` | 管理员 | 操作日志 |
| POST | `/admin/ai/chat` `/admin/ai/assist` | 管理员/审核员 | **预留**：`ai.enabled=false` 时返回 404/未启用；接口契约见需求规格 F26 |

## 8. 权限与脱敏（服务端强制）

- 公开放行：`POST /portal/register|login`；`GET /portal/home|rankings|search|tags|courses/**|canteens/**|vendors/**|dishes/**`（GET 详情与评价列表）。
- `/portal/**` 其余需登录；`/admin/**` 仅 `REVIEWER`/`ADMIN`；`/admin/**` 中用户、角色、档案、调分、日志、feature、revoke、appeals 仅 `ADMIN`。
- 评价 VO 脱敏：匿名/游客/教师/商家查看 → `匿名同学` 或 `认证学生`（不含昵称/院系/年级），仅显示信誉标签（优秀/良好/一般/较低/过低）；认证学生查看非匿名评价 → 昵称+院系+年级+信誉等级；永不返回 `student_no`、真实姓名、手机号、`user_id`。
- 教师/商家评论 VO：身份标签（`教师·学院` / `商家·食堂窗口店铺`）+ 无评分 + `已核实购买`（`is_related=0` 时）。
- 所有“评价资格/能否置顶/能否核实/能否上诉”均在 Service 层二次校验。
---

# 规则速查表与术语表（白话版 · 2026-12-15 定稿）

> 给组员看的“一页规则”。写代码前遇到“这个能不能做/该返回什么”，先查这里；与《需求规格说明书》和《数据库设计文档》一致。

## 1. 角色能力对照表

| 能做的事 | 游客 | 学生 | 教师/商家 | 审核员 | 管理员 |
|---|:--:|:--:|:--:|:--:|:--:|
| 浏览/搜索/榜单 | ✅ | ✅ | ✅ | ✅ | ✅ |
| 提交购买凭证 | ❌ | ✅ | 非关联对象可 ✅ | ❌ | ❌ |
| 学生打分评价（4维/3维） | ❌ | ✅ | ❌ | ❌ | ❌ |
| 关联对象内文字评论（无评分、免凭证） | ❌ | ❌ | ✅ | ❌ | ❌ |
| 非关联对象凭凭证文字评论（无评分） | ❌ | ❌ | ✅ | ❌ | ❌ |
| 置顶（仅关联对象，≤3 条） | ❌ | ❌ | ✅ | ❌ | ❌ |
| 匿名评价 | ❌ | ✅ | ❌ | ❌ | ❌ |
| 点赞/举报 | ❌ | ✅ | ✅ | ❌ | ❌ |
| 提交上诉（带材料） | ❌ | ✅ | ✅ | ❌ | ❌ |
| 凭证核实（通过/驳回/撤销） | ❌ | ❌ | ❌ | 通过/驳回 | 全部+撤销 |
| 评价审核 | ❌ | ❌ | ❌ | ✅ | ✅ |
| 举报处理 | ❌ | ❌ | ❌ | ✅ | ✅ |
| 上诉复核/改判 | ❌ | ❌ | ❌ | ❌ | ✅ |
| 基础档案/用户/标签/调分/日志 | ❌ | ❌ | ❌ | ❌ | ✅ |

> 审核员、管理员账号不参与学生评价与关联方评论。教师/商家不能回复评价、不能反查用户、不能评分、不能核实凭证。

## 2. 状态机速查

**购买凭证 purchase_proof.status**：`0 待核实 → 1 已通过 / 2 已驳回`；`1 已通过 → 3 已撤销`（仅管理员）。驳回可修改重提（回 0）；学生被驳回/撤销可 7 日内上诉。

**评价 status（course_review / dish_review）**：`0 待审核 → 1 已发布 / 2 已驳回`；`1 已发布 → 3 已隐藏`（举报/上诉成立或回溯复核）；`0/1 → 4 已删除`（作者删除；仅学生自己的评价）。编辑/追评后回 0 重审。被隐藏/驳回可 7 日内上诉（仅一次）。

**追评 review_reply.status**：`0 待审核 → 1 已发布 / 2 已驳回`。

**举报/上诉 report.status**：`0 待处理 → 1 成立 / 2 不成立`。
- 举报（biz=REPORT）：审核员处理；成立→评价隐藏 + 按严重程度扣作者信誉分；不成立且属恶意→扣举报人 10 分。
- 上诉（biz=APPEAL）：管理员处理；成立→改判（撤销凭证/恢复分数/隐藏评价/恢复评论）；不成立→驳回。

## 3. 信誉分速查

- 初始 100，范围 0–100；`user.credit_score`。
- 等级：≥80 良好（无标签）｜60–79 一般｜40–59 黄标「信誉较低」（可评）｜<40 红标「信誉过低」（禁止评论/追评；浏览、点赞、举报、提交凭证仍可用）。
- 变动（全部写 `credit_log`）：
  - 评价审核驳回 −5
  - 举报核实违规 −20（严重 −40）
  - 伪造凭证 −20（并撤销凭证、隐藏评价）
  - 恶意举报 −10
  - 评价设优质 +5（管理员）
  - 申诉成功：撤销原扣分
  - 每自然月无新违规 +2
  - 管理员人工调整：必填原因，写操作日志与流水
- 月恢复、系统扣分记录 `operator_id` 为空；管理员操作记 operator_id。

## 4. 购买凭证速查

- 提交字段：目标（COURSE/DISH）、凭证编号 proof_no、日期 consume_date、金额 amount（课程可空）、截图 proof_image（jpg/png ≤2MB）、备注。
- 一人一对象一凭证（`uk_proof_user_target` 唯一）；驳回/撤销可重新修改提交（回到待核实）。
- 平台审核员核对：课程=课程号/学期/选课记录；菜品=食堂→窗口/店铺→菜品、日期、金额、订单号是否一致。
- 同一凭证号在同一对象下只允许一个用户审核通过；同一订单号可对同一窗口/店铺的多道菜分别提交（由同一用户）。
- 学生评价/非关联教师商家评论时，Service 必须校验：存在 `status=1` 的凭证，且 `proof_id` 匹配。
- 撤销凭证（管理员）→ 关联评价隐藏、扣 20 分、写日志。

## 5. 评价规则速查

- 课程四维：给分 score_give、作业量 score_work、点名 score_call、收获 score_gain，均 1–5。
- 菜品三维：口味 score_taste、分量 score_portion、性价比 score_value，均 1–5；可填实付价 price_paid。
- 正文 10–1000 字；标签最多 3 个（来自 `tag` 字典）；禁止留联系方式/广告；不能给自己点赞。
- 一人一对象一评（`course_review` 唯一 `(course_id,user_id)`；`dish_review` 唯一 `(dish_id,user_id)`）。
- 发布后 7 天内可编辑 1 次（回待审核）；追评最多 2 次（每次审核，保持匿名状态）。
- 学生可匿名：`is_anonymous=1`；对外只显示「匿名同学」+ 信誉标签，不显示院系/学号/昵称/订单号/时分（只显示日期）。
- 每日限次：每人每日新增评价/追评 ≤5，提交凭证 ≤5。

## 6. 教师/商家规则速查

- 账号需管理员审核并绑定 `teacher_id`（教师）或 `vendor_id`（商家）；审核通过前只读。
- 关联对象 = 该教师的课程（`course.teacher_id = user.teacher_id`）/ 该商家的窗口或店铺及其菜品。
- 关联对象内：可发关联方文字评论（`is_related=1, proof_id=NULL, 无评分, is_anonymous=0`），可置顶/取消置顶（每对象≤3条，仅已发布内容，隐藏/驳回自动取消）。
- 非关联对象：提交凭证 → 平台核实通过 → 可发无评分文字评论（`is_related=0, proof_id=已通过凭证, 无评分, is_anonymous=0`）。不可置顶。
- 教师/商家只能提交上诉材料，**不能核实凭证**；不能回复评价；不能查看任何用户真实信息。

## 7. 举报与上诉速查

- 举报理由：人身攻击、虚假信息、广告引流、泄露隐私、与主题无关（5 类）。同一人同一评价一次。
- 上诉期限：处理结果（驳回/隐藏/扣分/撤销）后 7 个自然日；同一处理结果仅一次。
- report 表：`biz_type`(REPORT/APPEAL)、`target_type`(REVIEW/PROOF/CREDIT_LOG)、`evidence`、`evidence_image`、`status`、`handled_by`、`result`。

## 8. 榜单与统计速查

- 榜单：课程榜、窗口榜、店铺榜、菜品榜；周期 周/月/全部（自然周/月，北京时间）。
- 资格线：已发布学生评价（STUDENT, status=1）≥5 条。
- 综合分：课程=四维均值；菜品=三维均值；窗口/店铺=旗下菜品评价的均值。
- 贝叶斯平均：`WR = (v/(v+m))×R + (m/(v+m))×C`，m=5，C=全部学生已发布评价的全局均值。
- 只统计 STUDENT 评价；关联方评论、隐藏、驳回、待审、删除均不计。前 10 名展示样本数。

## 9. 术语表（白话）

| 术语 | 白话解释 |
|---|---|
| 凭证 / 购买凭证 | 证明你真的上过这门课 / 在这家店买过这道菜的订单或选课记录（截图 + 编号） |
| 核实 | 平台审核员人工核对凭证是否真实、是否对得上对象 |
| 撤销凭证 | 管理员发现凭证造假后作废，并同步隐藏对应评价、扣信誉分 |
| 关联对象 | 老师任教的课程 / 商家名下的窗口或店铺及其菜品 |
| 关联方评论 | 老师在自家课程、商家在自家店下发的纯文字评论，无星级、不计分 |
| 置顶 | 把已发布的评价或关联方评论放到评论区最上面，仅展示作用 |
| 信誉分 / 信用分 | 每个账号的 0–100 分信用值，花式扣分/加分，低于 40 禁止评论 |
| 匿名评价 | 仅学生可用；其他用户看不到是谁，后台仍能追溯到 user_id，违规照罚 |
| 上诉 | 对处理结果不服时，提交材料请管理员重新裁定（7 日内） |
| 举报 | 普通用户发现违规评价时提交，由审核员处理 |
| 贝叶斯平均 | 用全站均值修正小样本评分的排序公式，避免“1 条 5 分排第一” |
| 先审后发 | 评价/追评提交后进入待审核，审核通过后才公开 |
| 需求追踪矩阵 | 功能 ↔ 页面 ↔ 接口 ↔ 表 ↔ 测试用例的对应表，防漏项 |
| AI 助手（预留） | 后台默认关闭的占位功能，后续接入，不影响现有模块 |
---

## §6 数据库建表脚本（schema.sql，字段唯一依据）

```sql
-- ============================================================
-- 校园避雷针 · 大学课程与食堂点评社区 · 数据库建表脚本
-- 数据库：campus_review   MySQL 8.0 / utf8mb4
-- 说明：本脚本只建表（15 张），不删除已有表；重建请先手动 DROP DATABASE。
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
  CONSTRAINT fk_proof_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT chk_proof_target CHECK (target_type IN ('COURSE','DISH')),
  CONSTRAINT chk_proof_status CHECK (status IN (0,1,2,3))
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
  CONSTRAINT chk_cr_anon CHECK (is_anonymous IN (0,1))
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
  CONSTRAINT chk_dr_anon CHECK (is_anonymous IN (0,1))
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
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  PRIMARY KEY (id),
  KEY idx_report_biz_status (biz_type, status),
  KEY idx_report_target (target_type, target_id),
  KEY idx_report_reporter (reporter_id),
  CONSTRAINT fk_report_reporter FOREIGN KEY (reporter_id) REFERENCES `user` (id),
  CONSTRAINT chk_report_biz CHECK (biz_type IN ('REPORT','APPEAL')),
  CONSTRAINT chk_report_target CHECK (target_type IN ('COURSE_REVIEW','DISH_REVIEW','PROOF','CREDIT_LOG')),
  CONSTRAINT chk_report_status CHECK (status IN (0,1,2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='举报与上诉';

-- 13. 标签字典
CREATE TABLE IF NOT EXISTS tag (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  name VARCHAR(30) NOT NULL COMMENT '标签名',
  target_type VARCHAR(10) NOT NULL COMMENT 'COURSE / DISH',
  sort INT NOT NULL DEFAULT 0 COMMENT '排序',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  PRIMARY KEY (id),
  UNIQUE KEY uk_tag (target_type, name),
  CONSTRAINT chk_tag_target CHECK (target_type IN ('COURSE','DISH')),
  CONSTRAINT chk_tag_status CHECK (status IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签字典';

-- 14. 信誉分流水
CREATE TABLE IF NOT EXISTS credit_log (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id BIGINT NOT NULL COMMENT '用户',
  delta INT NOT NULL COMMENT '变动值（正加负减）',
  balance_after INT NOT NULL COMMENT '变动后余额',
  reason VARCHAR(100) NOT NULL COMMENT '原因',
  ref_type VARCHAR(20) DEFAULT NULL COMMENT '关联业务类型：REVIEW/PROOF/REPORT/APPEAL/MONTHLY',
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
```


---

> 结尾提醒：不理解的字段/接口先问组长，不要自己改 schema 或接口清单；每完成一小步就 `mvn -q compile` 自查。
