# 校园避雷针 · 大学课程与食堂点评社区

Web 应用开发实训期末项目（换题版，2026-12-15）。三个人协作，**Servlet 3.1 + JSP + JavaBean + JDBC**，不使用 Spring / SpringMVC / MyBatis / Hibernate。

## 团队
| 成员 | 角色 | 负责 |
|---|---|---|
| 徐豪杰（19） | 组长 | 统筹、数据库、公共基础（连接池/Filter/统一 JSON/日志）、账号认证、凭证服务、信誉分、后台审核、统计、用户、档案 |
| 刘文浩（43） | 组员 A | 课程模块（课程列表/详情、课程评价发布、教师关联方评论、课程标签筛选） |
| 朱俊颖（17） | 组员 B | 餐饮与门户（首页、食堂列表/详情、经营点详情、菜品详情、菜品评价、商家评论、榜单、搜索、个人中心展示） |

## 技术栈
- Java 8 语法（JDK 17 下用 Maven `--release 8` 编译）
- Servlet 3.1（javax.servlet）+ JSP + JavaBean + JDBC
- MySQL 8.0，数据库 `campus_review`（15 张表）
- Tomcat 9，上下文 `/campus-review`，端口 8082，WAR `campus-review.war`
- Maven WAR；Gson；HikariCP；mysql-connector-j
- 统一返回 `{code,message,data}`；包名 `com.campus`

## 目录
```text
docs/                      口径与分工、需求规格、规则速查、状态机、数据库设计、原型、团队协作包
sql/schema.sql             15 张表建表脚本（唯一字段依据）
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

## 核心规则（速览，详见 docs/团队协作/接口清单.md 与 规则速查表）
- 课程/菜品都要**购买凭证经平台审核员核实通过**后才能评价；一人一对象一评、可追评；
- 评分只属于学生：课程四维（给分/作业量/点名/收获）、菜品三维（口味/分量/性价比）；教师/商家只能发无评分文字评论（关联对象内免凭证并可置顶；非关联对象需平台核实凭证）；
- 匿名仅学生可选，只对外隐藏身份，后台可追溯、违规照罚；信誉分 <40 禁评、40–59 黄标「信誉较低」；
- 先审后发；举报由审核员处理、上诉由管理员复核（7 日内）；操作全部写 `credit_log` / `operation_log`；
- 榜单：资格线 ≥5 条学生已发布评价，`WR = (v/(v+m))R + (m/(v+m))C`（m=5，C=全站均值）；
- AI 助手仅后台预留位置（`ai.enabled=false` 默认关）。

## 分支与合并
- `main`：可提交/可演示版本，组长合并
- `dev`：集成分支，所有人从它拉 feature
  - 组员 A：`feature/liuwenhao-course`
  - 组员 B：`feature/zhujunying-dining`
- 合并前必须：`mvn -q compile` 通过 + 自测通过 + 按 `.github/pull_request_template.md` 提 PR，组长评审后合并。
- 提交规范见 `docs/团队协作/Git提交规范.md`。

## 文档索引
- `docs/00-口径与分工.docx`：定位、术语、角色权限、范围、分工、协作口径
- `docs/00-需求规格说明书.md`：F01–F26 功能清单、验收标准、需求追踪矩阵
- `docs/00-规则速查表与术语表.md`：白话规则速查
- `docs/00-状态机与页面流程图.md`：状态流转、页面流程、关键判定顺序
- `docs/数据库设计文档.docx` + `docs/ER图-概念.png`
- `docs/原型参考/前台-用户端.html` + `docs/原型参考/后台-管理端.html` + `docs/原型参考/截图/`（前台 12 页 + 后台 6 页，V2 视觉）
- `docs/团队协作/`：接口清单、schema、seed、任务书、带学完整包、测试用例、里程碑、部署手册
