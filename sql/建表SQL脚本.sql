-- =====================================================
-- SurveyKing Swing 问卷调查系统 - 建表SQL脚本
-- 数据库：MySQL 8.4
-- 字符集：utf8mb4
-- =====================================================

CREATE DATABASE IF NOT EXISTS survey DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE survey;

-- -----------------------------------------------------
-- 1. 管理员表 (admin)
-- -----------------------------------------------------
DROP TABLE IF EXISTS admin;
CREATE TABLE admin (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '管理员账号',
    password    VARCHAR(100) NOT NULL COMMENT '密码',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

INSERT INTO admin (username, password) VALUES ('admin', 'admin123');

-- -----------------------------------------------------
-- 2. 问卷表 (survey_info)
-- -----------------------------------------------------
DROP TABLE IF EXISTS survey_info;
CREATE TABLE survey_info (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    title       VARCHAR(200) NOT NULL COMMENT '问卷标题',
    description TEXT COMMENT '问卷说明',
    status      TINYINT DEFAULT 0 COMMENT '状态：0-未发布 1-已发布 2-已下架',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='问卷表';

-- -----------------------------------------------------
-- 3. 题目表 (question) —— 携带跳转配置、分值
-- -----------------------------------------------------
DROP TABLE IF EXISTS question;
CREATE TABLE question (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    survey_id     INT NOT NULL COMMENT '所属问卷ID',
    question_type VARCHAR(20) NOT NULL COMMENT '题目类型: radio-单选 checkbox-多选 textarea-简答',
    title         TEXT NOT NULL COMMENT '题目标题',
    options       TEXT COMMENT '选项JSON，例: [{"label":"A","value":"选项A"}]',
    score         INT DEFAULT 0 COMMENT '该题分值',
    answer        TEXT COMMENT '标准答案，客观题自动判分',
    jump_rules    TEXT COMMENT '跳转规则JSON，例: {"选项A":2,"选项B":0} 0=结束答题',
    sort          INT DEFAULT 0 COMMENT '排序序号',
    required      TINYINT DEFAULT 1 COMMENT '是否必填: 1-是 0-否',
    create_time   DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (survey_id) REFERENCES survey_info(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目表';

-- -----------------------------------------------------
-- 4. 答卷答案表 (answer_sheet) —— 存储考生得分
-- -----------------------------------------------------
DROP TABLE IF EXISTS answer_sheet;
CREATE TABLE answer_sheet (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    survey_id   INT NOT NULL COMMENT '问卷ID',
    respondent  VARCHAR(100) COMMENT '考生姓名/学号',
    answers     TEXT NOT NULL COMMENT '答案JSON',
    total_score INT DEFAULT 0 COMMENT '总分',
    score_detail TEXT COMMENT '每题得分明细JSON',
    status      VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending-待批阅 scored-已评分',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    FOREIGN KEY (survey_id) REFERENCES survey_info(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='答卷答案表';
