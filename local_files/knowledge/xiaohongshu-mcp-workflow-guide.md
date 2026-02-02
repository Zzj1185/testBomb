# 小红书 MCP 正确集成方案

## ❌ 之前的问题

直接用 HTTP Request 节点调用 MCP 服务会失败，因为 MCP 使用 **SSE (Server-Sent Events)** 协议。

---

## ✅ 正确方案：使用 n8n MCP 社区节点

### 步骤 1: 安装 MCP 社区节点

1. 登录 n8n：`http://101.43.149.208:5678`
2. 点击 **Settings** → **Community Nodes**
3. 在搜索框输入：`n8n-nodes-mcp`
4. 点击 **Install**
5. 重启 n8n（可能需要）

**用 iflow 重启 n8n**：
```bash
docker restart n8n-n8n-1
```

---

### 步骤 2: 创建新工作流

安装完成后，创建新工作流：

1. **Manual Trigger** 节点

2. **MCP Client** 节点（新安装的）
   - **SSE Endpoint**: `http://101.43.149.208:18060/mcp`
   - **Tools to Include**: `All` 或选择 `publish_content`
   - **Authentication**: `None`（如果需要）

3. **AI Agent** 节点（可选，Claude/OpenAI）
   - 在 **Tools** 部分连接 MCP Client
   - 这样 AI 可以自动调用小红书发布功能

---

### 步骤 3: 测试工作流

**简单方式**（不使用 AI）：
- 直接用 MCP Client 节点的 `publish_content` 工具
- 手动填写参数

**智能方式**（使用 AI）：
- 向 AI 说："帮我发布一条小红书笔记，内容是…"
- AI 自动调用 MCP 工具发布

---

## 🎯 快速开始

### 先安装社区节点

**用 iflow 执行**：

```bash
# 查看 n8n 日志，确认节点安装
docker logs n8n-n8n-1 --tail 50
```

安装完成后告诉我，我帮你创建新的工作流配置！

---

## 📚 参考资料

- n8n MCP 社区节点：https://www.npmjs.com/package/n8n-nodes-mcp
- xiaohongshu-mcp 文档：https://github.com/xpzouying/xiaohongshu-mcp
