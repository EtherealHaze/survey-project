# 📝 开发日志 — SurveyKing Swing 桌面问卷调查系统

## 项目概况
- **项目名称**：SurveyKing Swing — 桌面问卷调查系统
- **技术栈**：Java Swing + MySQL + JDBC + JFreeChart
- **开发周期**：约 3 周（软件工程实训课程设计）
- **开发模式**：基于 SurveyKing 开源项目二次改造 + AI Agent 辅助

---

## 迭代记录

### V1.0 — 数据库设计与基础架构
**时间**：第 1 周

**新增内容**：
- 设计 4 张核心数据表 E-R 模型（管理员、问卷、题目、答卷）
- 编写完整建表 SQL 脚本，含注释和初始化数据
- 搭建 Java Swing 项目骨架，分层设计（main/db/entity/view/service/chart）
- 实现 JDBC 数据库连接工具 DBUtil

### V1.1 — 登录与问卷管理
**时间**：第 1-2 周

**新增内容**：
- 管理员登录界面（LoginFrame），账号密码验证
- 问卷管理主界面（MainFrame），JTable 展示问卷列表
- 问卷创建/编辑对话框（SurveyEditDialog），支持标题、说明编辑
- 问卷发布/下架状态切换

### V1.2 — 题目管理与答题
**时间**：第 2 周

**新增内容**：
- 题目 CRUD：单选、多选、简答三种题型
- 选项 JSON 配置与动态渲染
- 题目逻辑跳转规则配置（选项→题号映射）
- 答题界面（AnswerFrame），动态加载题目
- 跳转算法实现：DFS 环路检测 + 运行时防死循环

### V1.3 — 阅卷评分与数据大屏
**时间**：第 3 周

**新增内容**：
- 客观题自动评分：匹配标准答案，计算得分
- 简答题人工批阅界面
- 总分自动核算 + score_detail 明细存储
- JFreeChart 数据可视化大屏（DataScreenFrame）
- 选项占比饼图、分数分段柱状图
- 平均分/最高分/最低分统计展示
- 小组 Logo 统一标识（所有窗口左上角）

---

## 踩坑复盘

### 1. Swing EDT 线程阻塞
**问题**：直接在 ActionListener 中执行数据库查询，UI 界面卡死。
**解决**：将数据库操作封装在 `SwingWorker.doInBackground()` 中，通过 `publish/process` 更新进度，`done()` 中回调 UI 更新。

### 2. 跳转死循环保护
**问题**：题1选项A跳转到题2，题2选项B跳转回题1，形成死循环。
**解决**：保存跳转规则时执行 DFS 环路检测；答题时维护 `visited` 集合，检测到重复题号直接结束答题并提示。

### 3. JFreeChart 中文乱码
**问题**：图表标题和标签中文显示为方框。
**解决**：在 ChartUtil 中显式设置支持中文的字体（`new Font("微软雅黑", Font.PLAIN, 14)`），对所有文本元素逐一配置。

### 4. JSON 字段处理
**问题**：JDBC 读写 TEXT 类型的 JSON 字段时，手动拼字符串容易出错。
**解决**：封装 JsonUtil 工具类，统一使用 Jackson/Gson 序列化/反序列化。存储前做格式校验，读取时捕获异常降级。

### 5. 多窗口数据不一致
**问题**：管理后台修改问卷后，已打开的答题窗口仍显示旧题目。
**解决**：窗口打开/切换时主动从数据库重新加载数据，不依赖窗口间传参。使用 `WindowListener` 监听窗口激活事件触发刷新。

### 6. MySQL 连接超时
**问题**：长时间空闲后数据库连接断开，下次操作报 `CommunicationsException`。
**解决**：DBUtil 实现连接有效性检测（`Connection.isValid()`），失效时自动重连。配置 JDBC 连接参数 `autoReconnect=true`。
