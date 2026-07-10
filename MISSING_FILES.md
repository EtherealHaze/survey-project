# ⚠️ 缺失文件清单

## Java 源代码文件

以下 Java 源代码文件在当前目录中**未找到**，项目目前仅有设计文档和依赖库：

| 预期位置 | 文件名 | 说明 |
|----------|--------|------|
| src/main/ | SurveyKingApp.java | 主程序入口 |
| src/db/ | DBUtil.java | JDBC 数据库连接工具 |
| src/entity/ | Admin.java, SurveyInfo.java, Question.java, AnswerSheet.java | 实体类 |
| src/view/ | LoginFrame.java, MainFrame.java, SurveyEditDialog.java, AnswerFrame.java, DataScreenFrame.java | Swing 视图层 |
| src/service/ | AdminService.java, SurveyService.java, QuestionService.java, AnswerService.java | 业务逻辑层 |
| src/chart/ | ChartUtil.java | JFreeChart 图表工具 |

## 已有文件
- lib/jfreechart-1.5.6.jar — JFreeChart 图表库
- sql/建表SQL脚本.sql — 4张核心表建表脚本（admin, survey_info, question, answer_sheet）
- 项目需求.txt — 功能需求与技术要求文档
- 简历项目经历-SurveyKing问卷系统.md — 项目经历描述

## 说明
当前目录仅包含项目的设计文档、数据库脚本和第三方依赖。Java 源代码可能位于其他位置或尚未创建。请将 Java 源文件放入对应的 src/ 子目录后重新提交。
