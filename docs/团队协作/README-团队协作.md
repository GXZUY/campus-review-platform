# 团队协作说明（校园避雷针 V1.0）

## 1. 我们的材料在哪
- 交付根目录：`校园避雷针-设计交付/`
  - `00-口径与分工.html/.docx`：统一口径、术语、角色、分工
  - `00-需求规格说明书.md`：功能清单 F01–F26、验收标准、追踪矩阵
  - `00-规则速查表与术语表.md`：**写代码前先看这个**
  - `00-状态机与页面流程图.md`：状态流转、页面流程、关键判定顺序
  - `01-原型设计/原型.html` + `截图/`：18 页原型
  - `02-数据库设计/数据库设计文档.html/.docx` + `ER图-概念.png`
  - `03-团队协作/`：schema.sql、seed-demo.sql、接口清单.md、任务书、带学包、测试清单、Git 规范等
- 个人学习：用自己身份的《组员A-AI带学完整包.md》/《组员B-AI带学完整包.md》跟着自己的 AI 一小步一小步写。

## 2. 分工
| 成员 | 角色 | 负责 |
|---|---|---|
| 徐豪杰（19） | 组长 | 统筹/数据库/公共基础（连接池、Filter、统一 JSON、日志）/账号认证/信誉分/后台审核（凭证、评价、举报、上诉）/统计/用户/档案 |
| 刘文浩（43） | 组员 A | 课程模块（列表、详情、课程评价发布、教师关联方评论、课程标签筛选） |
| 朱俊颖（17） | 组员 B | 餐饮与门户（首页、食堂列表/详情、经营点详情、菜品详情、菜品评价、商家评论、榜单、搜索、个人中心展示） |

## 3. 协作口径
- 远程仓库：`git@github.com:GXZUY/community-mutual-aid.git`；换题后新分支：`campus-review`（主，可运行/可演示）、`campus-review-dev`（开发集成）、`feature/姓名-模块`（旧题 `main`/`dev` 分支保留作历史）。
- 合并：组员提 PR 到 `dev`，组长评审后合并；`main` 仅组长合并。
- 提交规范、PR 模板见 `Git提交规范.md`、`pull_request_template.md`。
- 文档先行：改字段/接口先改 `schema.sql` 和 `接口清单.md` 再改代码，须组长确认。

## 4. 开发环境
- JDK 8 语法（JDK 17 下 `maven.compiler.release=8`），Maven，Tomcat 9，MySQL 8。
- 数据库 `campus_review`：`mysql -uroot -p --default-character-set=utf8mb4 < sql/schema.sql` 再执行 `seed-demo.sql`。
- 上下文 `/campus-review`，端口 8082，WAR `campus-review.war`。
- 环境自检：`powershell -File 环境自检.ps1`；详细步骤见 `启动与部署手册.md`。

## 5. 演示账号（密码均为 123456）
`admin`（管理员）· `reviewer`（审核员）· `xiaoming`（学生 100 分）· `xiaohong`（学生 55 分·信誉较低）· `xiaogang`（学生 30 分·信誉过低禁评）· `teacher01`（教师·计算机学院）· `merchant01`（商家·一食堂奶茶店）· `xiaoli/xiaozhang/xiaowang/xiaochen/xiaolin`（学生）· `teacher02`（待审核教师）
