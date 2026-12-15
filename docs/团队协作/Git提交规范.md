# Git 提交规范（校园避雷针）

## 分支
- `main`：始终可演示/可运行，只有组长合并；
- `dev`：集成分支，所有人从 `dev` 拉自己的 `feature/姓名-模块`（如 `feature/liuwenhao-course`、`feature/zhujunying-dining`）；
- 合并顺序：公共基础 → 账号/凭证 → 课程模块 → 餐饮与门户 → 审核/榜单 → 联调。

## 提交信息（Conventional Commits）
`<type>(<scope>): <简短说明>`
- type：`feat` 新功能 / `fix` 修复 / `docs` 文档 / `refactor` 重构 / `style` 样式 / `test` 测试 / `chore` 杂项
- 示例：
  - `feat(course): 课程列表支持学院与标签筛选`
  - `fix(proof): 驳回后重提状态未重置为待核实`
  - `docs(collab): 补充任务书验收清单`

## PR 规则
- 标题：`[组员A] feat(course): 课程列表与详情`；
- 描述按 `.github/pull_request_template.md` 填写：做了什么、怎么自测、影响范围、截图；
- 合并前必须：`mvn -q compile` 通过 + 自测通过 + 无冲突；
- 组长用 Review 指出问题，组员修改后再合并；不直接 push `main`。

## 禁止提交
- `target/`、IDE 配置（`.idea/` 中本机路径）、`*.run.xml`、`db.properties` 真实密码、日志、上传的图片；
- 参考 `.gitignore`；提交前 `git status` 自查。
