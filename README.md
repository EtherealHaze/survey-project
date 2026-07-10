# 📊 SurveyKing Swing — 桌面问卷调查系统

> 基于 Java Swing 的桌面问卷调查系统：问卷创建发布、逻辑跳转答题、自动阅卷评分、数据可视化大屏

## 📖 项目简介

SurveyKing Swing 是基于开源问卷项目 SurveyKing 进行二次改造的 Java Swing 桌面单机程序，作为软件工程实训课程设计成果。项目将 Web 前后端架构重构为桌面窗体程序，完整实现问卷创建发布、答题作答、题目逻辑跳转、自动阅卷评分、数据可视化大屏等功能闭环。

系统采用 MySQL 作为数据存储，JDBC 直连，JFreeChart 生成统计图表，覆盖软件工程全流程（需求分析 → 数据库设计 → 编码实现 → 测试用例 → 课设文档）。

**开发背景**：大二软件工程实训课程设计，学习 Java Swing 桌面开发、JDBC 数据库编程、JFreeChart 图表集成、软件工程文档编写。

## 🛠️ 技术栈

| 类别 | 技术 |
|------|------|
| 编程语言 | Java |
| 桌面框架 | Java Swing |
| 数据库 | MySQL 8.4 |
| 持久层 | 原生 JDBC |
| 图表组件 | JFreeChart 1.5.6 |
| 数据格式 | JSON（题项配置、跳转规则、答卷存储） |
| 开发工具 | IntelliJ IDEA / Eclipse |

## ✨ 核心功能

1. **🔐 管理员登录** — 账号密码登录后台，Session 状态管理
2. **📝 问卷 CRUD** — 创建/编辑/删除问卷，支持单选、多选、简答三种题型
3. **📤 问卷发布与下架** — 控制问卷状态（未发布/已发布/已下架）
4. **🧠 题目逻辑跳转** — 单选题每个选项可配置跳转目标（指定题号或直接结束），实现个性化答题路径
5. **✅ 自动阅卷评分** — 客观题自动匹配标准答案判分，简答题人工批阅，系统自动核算总分
6. **📊 数据可视化大屏** — JFreeChart 绘制选项占比饼图、分数分段柱状图，展示平均分/最高分/最低分
7. **📋 答卷管理** — 管理员查看全部答卷记录、批阅简答题、导出成绩
8. **🎨 小组 Logo 统一标识** — 所有窗口左上角固定展示小组 Logo

## 🚀 本地启动步骤

### 环境准备
```bash
# 1. 安装 JDK 17+
java -version

# 2. 安装 MySQL 8.4
# 3. 创建数据库并导入建表脚本
mysql -u root -p < sql/建表SQL脚本.sql
```

### 编译与运行
```bash
# 1. 编译（将 lib/*.jar 加入 classpath）
javac -cp "lib/*" -d out src/**/*.java

# 2. 运行
java -cp "out;lib/*" main.SurveyKingApp
```

### 数据库配置
在 `src/db/DBUtil.java` 中修改数据库连接参数：
```java
private static final String URL = "jdbc:mysql://localhost:3306/survey";
private static final String USER = "root";
private static final String PASSWORD = "your_password";
```

## 📁 目录结构

```
survey-project/
├── src/                    # Java 源代码
│   ├── main/               # 主程序入口
│   ├── db/                 # JDBC 数据库工具
│   ├── entity/             # 实体类（Admin, SurveyInfo, Question, AnswerSheet）
│   ├── view/               # Swing 视图层（LoginFrame, MainFrame, etc.）
│   ├── service/            # 业务逻辑层
│   └── chart/              # JFreeChart 图表工具
├── sql/
│   └── 建表SQL脚本.sql      # 4张核心表建表脚本
├── lib/
│   └── jfreechart-1.5.6.jar
├── docs/
│   ├── dev-log.md          # 开发日志
│   └── screenshots/        # 截图目录
├── MISSING_FILES.md        # ⚠️ Java源文件缺失清单
├── .gitignore
└── README.md
```

## 🔧 开发难点与解决方案

### 1. 多窗口数据同步
**难点**：管理后台修改问卷后，答题窗口需要实时反映最新题目和跳转规则，Java Swing 窗口间数据传递复杂。
**方案**：采用"中心数据模型 + 观察者刷新"模式。所有窗口通过 Service 层操作数据库，打开/切换窗口时重新从数据库加载最新数据，避免窗口间直接传参导致的同步问题。

### 2. 答题跳转死循环
**难点**：管理员配置跳转规则时可能形成循环（题1→题2→题1），导致考生答题时陷入死循环。
**方案**：在跳转规则保存时进行环路检测（DFS 遍历跳转图），发现循环立即提示管理员修改。答题运行时维护已访问题目集合，检测到重复访问自动终止答题。

### 3. Swing 主线程阻塞（Event Dispatch Thread）
**难点**：数据库查询、图表渲染等耗时操作在主线程（EDT）执行时，会导致 UI 界面卡死无响应。
**方案**：使用 `SwingWorker` 将耗时操作移至子线程执行。数据库查询在 `doInBackground()` 中完成，UI 更新在 `done()` 中通过 `EventQueue.invokeLater()` 回调主线程，确保界面流畅。

### 4. MySQL JSON 字段读写问题
**难点**：题目表的 `options`（选项JSON）、`jump_rules`（跳转规则JSON）、答卷表的 `answers`（答案JSON）存储为 JSON 字符串，JDBC 读写时需要手动序列化/反序列化，容易因转义字符导致 JSON 损坏。
**方案**：封装 `JsonUtil` 工具类统一处理 JSON 序列化/反序列化，使用标准库（Jackson/Gson）替代手动拼接字符串。数据库写入前做 JSON 格式校验，读取时捕获解析异常并降级处理。

### 5. JDBC 连接管理
**难点**：每次数据库操作都新建/关闭连接，高并发答题时连接开销大，且未正确关闭的连接会导致连接泄漏。
**方案**：封装 `DBUtil` 连接工具类，使用简单的连接池模式（复用连接、超时回收）。所有数据库操作使用 try-with-resources 确保连接/Statement/ResultSet 正确关闭。

### 6. JFreeChart 中文乱码
**难点**：JFreeChart 默认字体不支持中文，图表标题、图例、坐标轴标签显示为方框。
**方案**：在 ChartUtil 中显式设置中文字体（宋体/微软雅黑），覆盖图表的 title、legend、axis label 等所有文本元素的字体配置。

## 📸 项目截图

> 截图存放于 `docs/screenshots/` 目录

## 📝 开发背景

本项目为大二软件工程实训课程设计成果，基于开源问卷项目 SurveyKing 进行架构改造，将 Web（Vue + Spring Boot）架构迁移为 Java Swing 桌面单体程序。项目完整覆盖软件工程全流程：

1. **需求分析**：梳理问卷系统的核心用例（创建问卷、答题、评分、统计）
2. **数据库设计**：设计 4 张核心表的 E-R 模型，编写 SQL 建表脚本
3. **系统设计**：绘制系统功能结构图、数据流图 DFD、E-R 图
4. **编码实现**：Java Swing 窗体开发 + JDBC 数据持久化 + JFreeChart 可视化
5. **测试文档**：编写测试用例报告，覆盖登录、答题、评分、跳转等核心流程

技术层面学习了：
- Java Swing 桌面 GUI 开发（JFrame, JPanel, JTable, JDialog, 布局管理器）
- JDBC 数据库编程（连接管理、CRUD、事务处理）
- JSON 数据处理与序列化
- JFreeChart 图表集成与定制化渲染
- 软件工程文档编写规范
