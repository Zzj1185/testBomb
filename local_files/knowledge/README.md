# 知识库目录

这个目录用于存放你的结构化知识和参考资料，可以被 n8n 工作流读取和使用。

## 适合存放的内容

- 📚 **产品知识库**: 产品说明、FAQ、使用指南
- 🎯 **写作模板**: 文案模板、SEO 关键词列表
- 📋 **数据参考**: 常用数据、配置文件
- 🧠 **AI 提示词库**: 精心调试的 Prompt 模板

## 推荐格式

建议使用 **Markdown (.md)** 格式，因为：
- 易于编辑和版本控制
- 可以包含代码块、表格、列表等结构
- AI 模型更容易理解和处理

## 使用场景示例

1. **RAG (检索增强生成)**: 
   - 存放专业领域知识
   - n8n 工作流根据问题检索相关内容
   - 结合 AI 生成更准确的回答

2. **内容创作辅助**:
   - 存放品牌 Tone & Manner 指南
   - 产品卖点和特色描述
   - 让 AI 生成符合品牌风格的内容

3. **模板库**:
   - 小红书文案模板
   - 邮件模板
   - 报告模板

## 示例目录结构

```
knowledge/
├── brand-guidelines.md          # 品牌指南
├── product-specs/               # 产品规格
│   ├── product-a.md
│   └── product-b.md
├── templates/                   # 模板库
│   ├── xiaohongshu-template.md
│   └── email-template.md
└── prompts/                     # AI 提示词
    ├── content-writing.md
    └── image-generation.md
```

## 在 n8n 中使用

在工作流中使用 "Read/Write Files from Disk" 节点：
- 路径: `/local_files/knowledge/你的文件.md`
- 可以读取内容后传递给 AI 节点使用

---

## 📋 小红书自动发布项目文档

### 快速开始 ⭐

| 文档 | 说明 |
|------|------|
| [Cookie 认证指南](./xiaohongshu-cookie-auth-guide.md) | **推荐**：最简单、稳定的认证方式 |
| [快速开始](./n8n-xiaohongshu-quickstart.md) | n8n 工作流配置教程 |
| [API 端点文档](./xiaohongshu-api-endpoints.md) | 完整 API 接口说明 |

### 配置与调试

| 文档 | 说明 |
|------|------|
| [服务器配置](./server-config.md) | Docker 容器配置 |
| [API 测试指南](./xiaohongshu-api-testing-guide.md) | 诊断连接问题 |
| [登录调试](./xiaohongshu-login-debugging.md) | 浏览器自动化问题排查 |
