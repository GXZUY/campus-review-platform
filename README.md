# 校园智服 · 智慧校园综合服务平台（评价模块：校园避雷针）

Web 应用开发实训期末项目（2026-12-18 · 原型 V45）。三人协作，**Servlet 3.1 + JSP + JavaBean + JDBC**，不使用 Spring / SpringMVC / MyBatis / Hibernate。

## 团队与分工（V45）

| 成员 | 角色 | 负责 |
|---|---|---|
| 徐豪杰（19） | 组长 | 统筹、数据库、公共基础（连接池/Filter/统一 JSON/日志）、登录注册、商家端 8 屏、后台治理、统计、部署 |
| 刘文浩（43） | 组员 A | 发现与社区：门户、美食发现、搜索、推荐、食堂地图、食堂/窗口/菜品详情、贴吧 |
| 朱俊颖（17） | 组员 B | 评价与用户：凭证、评价/晒单、榜单、个人中心、消息中心、拼单大厅、预约取餐 |

## 技术栈
- Java 8 语法（JDK 17 下用 Maven `--release 8` 编译）
- Servlet 3.1（javax.servlet）+ JSP + JavaBean + JDBC
- MySQL 8.0，数据库 `campus_review`（23 张表）
- Tomcat 9，上下文 `/campus-review`，端口 8082，WAR `campus-review.war`
- Maven WAR；Gson；HikariCP；mysql-connector-j
- 统一返回 `{code,message,data}`；包名 `com.campus`

## 目录
```text
docs/                      口径与分工、需求规格 V2、规则速查、状态机 V45、数据库 V2、原型参考、团队协作包
sql/schema.sql             23 张表建表脚本（唯一字段依据）
sql/seed-demo.sql          演示数据（13 账号、5 课程、2 食堂、5 经营点、8 菜品、25 凭证、24 评价…）
src/main/java/com/campus/
  common/                  DBUtil、Result、PageResult、JsonUtil、PasswordUtil（组长维护）
  filter/                  EncodingFilter、AuthFilter（组长维护）
  entity/ dto/ dao/ service/ controller.portal/ controller.admin/
src/main/webapp/
  WEB-INF/views/portal/    用户端 JSP
  WEB-INF/views/admin/     管理端 JSP
  static/                  Bootstrap 5 / jQuery / ECharts 本地资源
```

## 快速开始
1. 安装 JDK 8（或 JDK 17 + `maven.compiler.release=8`）、Maven、Tomcat 9、MySQL 8。
2. 建库与演示数据（详见 `docs/团队协作/启动与部署手册.md`）：
   ```bash
   mysql -uroot -p --default-character-set=utf8mb4 < sql/schema.sql
   mysql -uroot -p --default-character-set=utf8mb4 < sql/seed-demo.sql
   ```
3. 复制 `src/main/resources/db.properties.example` 为 `db.properties` 填本机数据库密码（不进仓库）。
4. IDEA 打开本目录，配置 Tomcat 9：Deployment 选 `campus-review:war exploded`，Application context `/campus-review`，端口 8082。
5. 启动访问 `http://localhost:8082/campus-review/`。

## 演示账号（密码均为 123456）
`admin`（管理员）· `reviewer`（审核员）· `xiaoming`（学生 100）· `xiaohong`（学生 55 信誉较低）· `xiaogang`（学生 30 信誉过低禁评）· `teacher01`（教师 · 计算机学院）· `merchant01`（商家 · 一食堂奶茶店）· `xiaoli/xiaozhang/xiaowang/xiaochen/xiaolin`（学生）· `teacher02`（待审核教师）

## 核心规则（速览）
- 菜品必须**购买凭证经平台审核员核实通过**后才能评价；一人一菜一评、可追评；
- 评分只属于学生：菜品三维（口味/分量/性价比）；商家只能发无评分文字评论（关联对象内免凭证并可置顶）；
- 匿名仅学生可选，只对外隐藏身份，后台可追溯、违规照罚；信誉分 <40 禁评、40–59 黄标；
- 先审后发；举报由审核员处理、上诉由管理员复核（7 日内）；操作全部写 `credit_log` / `operation_log`；
- 榜单：资格线 ≥5 条学生已发布评价，`WR = (v/(v+m))R + (m/(v+m))C`（m=5，C=全站均值）；
- 拼单只做组队与备餐协同，不代收钱、不垫付；预约取餐按时段放号，商家用取餐码核销。

## 分支与合并
- `main`：可提交/可演示版本，组长合并
- `dev`：集成分支，所有人从它拉 feature
  - 组员 A：`feature/liuwenhao-discover`
  - 组员 B：`feature/zhujunying-review`
- 合并前必须：`mvn -q compile` 通过 + 自测通过 + 按 `.github/pull_request_template.md` 提 PR，组长评审后合并。
- 提交规范见 `docs/团队协作/Git提交规范.md`。

## 文档索引
- `docs/README-设计交付说明.md`：V45 交付总入口
- `docs/00-需求规格说明书.md`：V2.0 功能清单 F01–F56
- `docs/00-规则速查表与术语表.md`：白话规则速查
- `docs/00-状态机与页面流程图.md`：V45 三端页面流程 + 拼单/预约/消息状态机
- `docs/数据库设计文档-V2-校园智服.md` + `docs/ER图-概念.png`
- `docs/原型参考/前台-用户端.html` + `后台-管理端.html` + `商家端-食堂窗口.html` + `截图/`（37 屏）
- `docs/团队协作/`：接口清单、schema、seed、任务书 A/B、带学完整包、测试用例、里程碑、部署手册
