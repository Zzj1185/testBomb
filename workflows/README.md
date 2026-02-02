# 工作流目录

这个目录用于存放 n8n 工作流的 JSON 文件，方便版本控制和备份。

## 使用方法

### 导出工作流
1. 在 n8n 界面中打开你的工作流
2. 点击右上角的 "..." 菜单
3. 选择 "Download" 下载 JSON 文件
4. 将文件保存到这个 `workflows/` 目录

### 导入工作流
1. 在 n8n 界面中点击 "+" 创建新工作流
2. 点击右上角的 "..." 菜单
3. 选择 "Import from File"
4. 选择 `workflows/` 目录中的 JSON 文件

## 命名规范建议

使用描述性的文件名，例如：
- `auto-post-xiaohongshu.json` - 小红书自动发布
- `image-generator-workflow.json` - AI 图片生成流程
- `daily-content-scheduler.json` - 每日内容调度器

## 版本控制

建议使用 Git 来管理这个目录，这样可以追踪工作流的变更历史。
