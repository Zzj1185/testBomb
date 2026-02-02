# 小红书 Cookie 认证完全指南 🍪

## 📌 为什么使用 Cookie？

由于小红书 API 的浏览器自动化登录存在超时问题，使用 **Cookie 认证**是一个快速、可靠的替代方案：

- ✅ **立即可用** - 无需等待浏览器自动化修复
- ✅ **稳定可靠** - 绕过复杂的登录流程
- ✅ **简单配置** - 只需复制粘贴 Cookie
- ⚠️ **需要定期更新** - Cookie 通常有效期 7-30 天

---

## 🚀 快速开始（三步走）

### 步骤 1: 登录小红书创作者平台

1. 打开浏览器（推荐 Chrome 或 Edge）
2. 访问：**https://creator.xiaohongshu.com/**
3. 使用你的账号密码登录
4. 确认已成功登录到创作者后台

---

### 步骤 2: 提取 Cookie

#### 方法 A: 使用开发者工具（推荐）

1. **按 F12 打开开发者工具**
2. **切换到 "Network"（网络）标签**
3. **刷新页面** (Ctrl+R / Cmd+R)
4. **在请求列表中点击任意请求**
5. **找到 "Request Headers"（请求头）**
6. **找到 "Cookie:" 那一行**
7. **复制整个 Cookie 值**

![提取 Cookie 示例](https://via.placeholder.com/800x400?text=Chrome+DevTools+Network+Tab)

**完整的 Cookie 看起来像这样**：
```
a1=...; webId=...; gid=...; web_session=...; xsecappid=...; ...
```

#### 方法 B: 使用浏览器扩展（更简单）

推荐扩展：
- **EditThisCookie** (Chrome)
- **Cookie-Editor** (Firefox/Chrome)

安装后：
1. 点击扩展图标
2. 点击 "Export" / "导出"
3. 选择 "Header String" 格式
4. 复制整个字符串

---

### 步骤 3: 在 n8n 中配置 Cookie

#### 完整工作流配置

**节点 1: Manual Trigger**
- 添加方式：搜索 "Manual Trigger"
- 不需要配置

**节点 2: Set - 设置发布内容**

```json
{
  "title": "测试笔记标题 ✨",
  "content": "这是使用 Cookie 认证发布的测试内容～",
  "tags": ["测试", "n8n自动化"]
}
```

**节点 3: HTTP Request - 发布笔记（使用 Cookie）**

配置如下：

**基础设置**：
- **Method**: POST
- **URL**: `http://xhs-api:3000/api/note/publish`

**Headers** 👇 **重点在这里**：
```json
{
  "Content-Type": "application/json",
  "Cookie": "把你复制的完整 Cookie 粘贴在这里"
}
```

**Body** (JSON 格式)：
```json
{
  "platform": "rednote",
  "title": "={{ $node['Set'].json.title }}",
  "content": "={{ $node['Set'].json.content }}",
  "tags": "={{ $node['Set'].json.tags }}"
}
```

**Options**：
- **Timeout**: 30000

---

## 🔧 完整配置示例

### n8n HTTP Request 节点完整 JSON

如果你想直接粘贴配置，使用下面的模板：

```json
{
  "method": "POST",
  "url": "http://xhs-api:3000/api/note/publish",
  "authentication": "none",
  "sendHeaders": true,
  "headerParameters": {
    "parameters": [
      {
        "name": "Content-Type",
        "value": "application/json"
      },
      {
        "name": "Cookie",
        "value": "你的完整Cookie字符串"
      }
    ]
  },
  "sendBody": true,
  "bodyContentType": "json",
  "jsonParameters": true,
  "jsonBody": {
    "platform": "rednote",
    "title": "={{ $node['Set'].json.title }}",
    "content": "={{ $node['Set'].json.content }}",
    "tags": "={{ $node['Set'].json.tags }}"
  },
  "options": {
    "timeout": 30000
  }
}
```

---

## 📝 实际测试步骤

### 1. 准备测试内容

在 **Set 节点**中设置：
```json
{
  "title": "n8n 自动发布测试",
  "content": "如果你在小红书看到这条内容，说明 Cookie 认证成功了！🎉",
  "tags": ["测试", "自动化"]
}
```

### 2. 执行工作流

1. 点击右上角 **"Execute Workflow"**
2. 查看每个节点的输出

### 3. 验证结果

**成功的标志** ✅：
- HTTP Request 节点显示绿色
- Response 中看到类似：
  ```json
  {
    "success": true,
    "data": {
      "note_id": "...",
      "url": "..."
    }
  }
  ```
- 在小红书 APP 或创作者平台能看到发布的内容

**失败的标志** ❌：
- 节点显示红色
- 错误信息类似：
  ```
  401 Unauthorized
  或
  403 Forbidden
  ```
  → 说明 Cookie 无效或已过期

---

## ⚠️ Cookie 管理注意事项

### Cookie 有效期

| 场景 | 有效期 |
|------|--------|
| 正常使用 | 通常 7-30 天 |
| 修改密码 | **立即失效** |
| 退出登录 | **立即失效** |
| 长期不活跃 | 可能提前失效 |

### 如何知道 Cookie 过期了？

**现象**：
- n8n 工作流执行失败
- 返回 401 或 403 错误
- 提示 "请重新登录"

**解决**：
1. 重新登录小红书创作者平台
2. 提取新的 Cookie
3. 在 n8n 中更新 Cookie 值

### Cookie 安全建议

> [!CAUTION]
> **Cookie 相当于你的登录凭证，务必保密！**

- ❌ 不要分享给他人
- ❌ 不要提交到 GitHub 等公开平台
- ✅ 使用 n8n 的环境变量存储 Cookie
- ✅ 定期更换密码和 Cookie

---

## 🎯 使用环境变量管理 Cookie（推荐）

### 为什么使用环境变量？

- 🔒 更安全
- 🔄 易于更新（不用每次修改工作流）
- 📦 多个工作流共用同一个 Cookie

### 配置步骤

#### 1. 在服务器上设置环境变量

编辑 n8n 的 `compose.yaml` 或 `.env` 文件：

```yaml
# compose.yaml
services:
  n8n:
    environment:
      - XHS_COOKIE=你的完整Cookie字符串
```

或在 `.env` 文件中：
```bash
XHS_COOKIE=你的完整Cookie字符串
```

#### 2. 重启 n8n

```bash
docker-compose restart n8n
```

#### 3. 在 n8n 工作流中引用

在 HTTP Request 的 Headers 中：

```json
{
  "Content-Type": "application/json",
  "Cookie": "={{ $env.XHS_COOKIE }}"
}
```

---

## 🔍 故障排查

### 问题 1: Cookie 复制不完整

**症状**：发布失败，返回 401

**解决**：
- 确保复制了 **整个** Cookie 字符串
- Cookie 通常很长（可能有数千个字符）
- 不要在中间截断

### 问题 2: Cookie 包含换行符

**症状**：请求失败，格式错误

**解决**：
- Cookie 应该是 **单行字符串**
- 删除所有换行符和空格
- 使用文本编辑器的 "查找替换" 功能

### 问题 3: 仍然返回 401

**可能原因**：
1. Cookie 已过期 → 重新登录提取
2. 账号在其他地方登录 → Cookie 被覆盖
3. API 端点需要额外的 Headers

**调试方法**：
```bash
# 在服务器上测试（通过 iflow）
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: 你的Cookie" \
  -d '{"platform":"rednote","title":"测试","content":"测试内容"}'
```

### 问题 4: Cookie 中包含特殊字符

**症状**：JSON 解析错误

**解决**：
- 在 n8n 中使用 **单引号** 或转义特殊字符
- 或使用环境变量（推荐）

---

## 📊 Cookie vs 自动化登录对比

| 特性 | Cookie 认证 | 浏览器自动化登录 |
|------|-------------|-----------------|
| 设置难度 | ⭐ 简单 | ⭐⭐⭐ 复杂 |
| 稳定性 | ⭐⭐⭐⭐ 高 | ⭐⭐ 中等 |
| 维护成本 | ⭐⭐ 需定期更新 | ⭐ 自动续期 |
| 安全性 | ⭐⭐⭐ 中等 | ⭐⭐⭐⭐ 高 |
| 推荐场景 | 快速测试/个人使用 | 生产环境/长期运行 |

---

## 🎉 成功案例

### 定时发布工作流

使用 Cookie 认证 + Schedule Trigger：

```
Schedule Trigger (每天 9:00)
  ↓
读取待发布内容（从文件/数据库）
  ↓
HTTP Request (使用 Cookie 发布)
  ↓
记录发布结果
```

### 批量发布工作流

```
Manual Trigger
  ↓
读取多条内容（CSV/JSON）
  ↓
Loop 循环
  ↓
HTTP Request (使用 Cookie 发布)
  ↓
等待 5 秒（避免频率限制）
```

---

## 📚 相关文档

- [小红书 API 端点文档](./xiaohongshu-api-endpoints.md)
- [n8n 快速入门](./n8n-xiaohongshu-quickstart.md)
- [服务器配置](./server-config.md)
- [浏览器自动化登录调试](./xiaohongshu-login-debugging.md)

---

## 💡 小贴士

1. **保存 Cookie 模板**：创建一个专门的 n8n Credential 类型存储 Cookie
2. **监控 Cookie 有效性**：添加一个健康检查工作流，定期测试 Cookie 是否有效
3. **自动通知**：Cookie 失效时发送邮件/通知提醒更新
4. **备份工作流**：定期导出工作流 JSON，避免配置丢失

---

## ❓ 需要帮助？

如果遇到问题：
1. 检查本文档的 [故障排查](#-故障排查) 部分
2. 查看 [完整配置示例](#-完整配置示例)
3. 确认已按照 [步骤 2](#步骤-2-提取-cookie) 正确提取 Cookie
4. 联系我获取更多支持！😊
