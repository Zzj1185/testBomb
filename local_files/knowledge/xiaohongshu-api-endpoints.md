# 小红书 API 完整端点文档

## 服务信息

- **名称**: rednote-mcp
- **描述**: RedNote MCP API Server  
- **版本**: 0.2.3
- **支持平台**: 小红书 (rednote)
- **认证状态**: 已禁用（`REDNOTE_AUTH_DISABLED=true`）

---

## 📋 完整端点列表

### 1. 系统信息端点

#### GET /api/health
**健康检查**

```bash
curl http://xhs-api:3000/api/health
```

响应：
```json
{
  "success": true,
  "status": "ok",
  "timestamp": "2026-01-29T15:20:18.564Z",
  "version": "0.2.3"
}
```

#### GET /api/version
**版本信息**

```bash
curl http://xhs-api:3000/api/version
```

响应：
```json
{
  "success": true,
  "version": "0.2.3",
  "name": "rednote-mcp",
  "description": "RedNote MCP API Server"
}
```

#### GET /api/platforms
**获取支持的平台列表**

```bash
curl http://xhs-api:3000/api/platforms
```

响应：
```json
{
  "success": true,
  "data": [
    {
      "type": "rednote",
      "name": "小红书",
      "supported": true
    }
  ],
  "count": 1
}
```

#### GET /api/platforms/:platform/status
**获取指定平台状态**

```bash
curl http://xhs-api:3000/api/platforms/rednote/status
```

---

### 2. 认证端点

#### POST /api/auth/login
**用户登录**

> [!IMPORTANT]
> 在发布内容前，可能需要先登录小红书账号

**请求体**（推测，需要根据实际测试调整）:
```json
{
  "username": "your_username",
  "password": "your_password",
  "platform": "rednote"
}
```

**n8n 配置示例**:
```json
{
  "method": "POST",
  "url": "http://xhs-api:3000/api/auth/login",
  "headers": {
    "Content-Type": "application/json"
  },
  "body": {
    "username": "{{ $json.username }}",
    "password": "{{ $json.password }}",
    "platform": "rednote"
  }
}
```

---

### 3. 内容管理端点

#### POST /api/content/publish ⭐
**发布内容**（核心功能）

**请求体格式**（需要测试确认具体参数）:
```json
{
  "platform": "rednote",
  "title": "笔记标题",
  "content": "笔记正文内容",
  "images": ["图片URL1", "图片URL2"],
  "tags": ["标签1", "标签2"],
  "location": "地点（可选）"
}
```

**n8n 配置示例**:
```json
{
  "method": "POST",
  "url": "http://xhs-api:3000/api/content/publish",
  "headers": {
    "Content-Type": "application/json"
  },
  "body": {
    "platform": "rednote",
    "title": "{{ $json.title }}",
    "content": "{{ $json.content }}",
    "images": {{ $json.images }},
    "tags": {{ $json.tags }}
  }
}
```

#### POST /api/content/search
**搜索内容**

```json
{
  "platform": "rednote",
  "keyword": "搜索关键词",
  "page": 1,
  "limit": 20
}
```

#### POST /api/content/details
**获取内容详情**

```json
{
  "platform": "rednote",
  "content_id": "笔记ID"
}
```

#### POST /api/content/comments
**获取评论**

```json
{
  "platform": "rednote",
  "content_id": "笔记ID",
  "page": 1,
  "limit": 20
}
```

#### POST /api/platform/status
**获取平台状态**

```json
{
  "platform": "rednote"
}
```

---

## 🔍 测试端点的方法

### 方法 1: 使用 curl（通过 iflow）

```bash
# 测试发布端点（需要实际参数）
curl -X POST http://localhost:3000/api/content/publish \
  -H "Content-Type: application/json" \
  -d '{
    "platform": "rednote",
    "title": "测试标题",
    "content": "测试内容"
  }'
```

### 方法 2: 在 n8n 中测试

1. 创建 Manual Trigger
2. 添加 HTTP Request 节点
3. 配置 URL 和请求体
4. Execute 测试

---

## 📝 使用注意事项

### 1. 认证流程

虽然 API 认证已禁用，但**小红书账号登录**可能仍然需要：

```
1. 调用 /api/auth/login 登录
   ↓
2. 获取 session/token（如果有）
   ↓
3. 在后续请求中使用
```

### 2. 图片处理

发布时如果需要图片：
- 图片可能需要先上传获得 URL
- 或者使用公网可访问的图片 URL
- 检查 API 是否支持 base64 格式

### 3. 错误处理

API 响应格式：
```json
{
  "success": true/false,
  "data": {},
  "error": "错误信息",
  "code": "错误代码"
}
```

在 n8n Function 节点中检查：
```javascript
const response = $input.all()[0].json;

if (response.success) {
  return [{
    json: {
      status: "published",
      data: response.data
    }
  }];
} else {
  throw new Error(`发布失败: ${response.error}`);
}
```

---

## 🚀 下一步测试建议

### 给 iflow 运行，测试发布端点：

```bash
# 测试最简单的发布请求
curl -X POST http://localhost:3000/api/content/publish \
  -H "Content-Type: application/json" \
  -d '{
    "platform": "rednote",
    "title": "测试笔记",
    "content": "这是一条测试内容"
  }'

# 查看返回的具体错误信息，了解需要哪些必填参数
```

根据返回结果，我们就能知道：
1. 是否需要先登录
2. 需要哪些必填参数
3. 图片如何处理
4. 响应格式是什么

---

## 📚 相关文档

- [服务器配置](./server-config.md)
- [n8n 工作流模板](./n8n-workflow-templates.md)
- [n8n 快速入门](./n8n-quick-start.md)
