# 小红书 API 使用指南

## API 服务信息

- **Docker 镜像**: donney521/xhs-tools-amd64
- **容器名称**: xhs-api
- **端口**: 3000
- **在 n8n 中的访问地址**: `http://101.43.149.208:3000` 或 `http://xhs-api:3000`

## 常用 API 端点

> [!NOTE]
> 以下端点是基于常见的小红书 API 工具推测的，具体请参考该镜像的官方文档或 API 文档

### 1. 笔记发布相关

#### 发布图文笔记
```http
POST /api/note/publish
Content-Type: application/json

{
  "title": "笔记标题",
  "content": "笔记正文内容",
  "images": ["图片URL1", "图片URL2"],
  "tags": ["标签1", "标签2"],
  "location": "地点名称"
}
```

#### 发布视频笔记
```http
POST /api/note/publish-video
Content-Type: application/json

{
  "title": "视频标题",
  "content": "视频描述",
  "video_url": "视频文件URL",
  "cover_url": "封面图URL",
  "tags": ["标签1", "标签2"]
}
```

### 2. 内容管理

#### 获取笔记列表
```http
GET /api/note/list?page=1&limit=20
```

#### 删除笔记
```http
DELETE /api/note/{note_id}
```

#### 更新笔记
```http
PUT /api/note/{note_id}
Content-Type: application/json

{
  "title": "新标题",
  "content": "新内容"
}
```

### 3. 数据分析

#### 获取笔记数据
```http
GET /api/note/analytics/{note_id}
```

响应示例：
```json
{
  "views": 1234,
  "likes": 56,
  "comments": 12,
  "shares": 3,
  "collects": 8
}
```

## 在 n8n 中使用示例

### 场景 1: 自动发布 AI 生成的小红书笔记

#### 工作流结构
```
1. Schedule Trigger (定时触发)
   ↓
2. OpenAI Node (生成文案)
   ↓
3. DALL-E Node (生成配图)
   ↓
4. HTTP Request (调用小红书 API 发布)
   ↓
5. Write File (保存发布记录)
```

#### HTTP Request 节点配置

**基础设置**:
- **Method**: POST
- **URL**: `http://101.43.149.208:3000/api/note/publish`

**Headers**:
```json
{
  "Content-Type": "application/json"
}
```

**Body** (使用表达式):
```json
{
  "title": "{{ $json.ai_title }}",
  "content": "{{ $json.ai_content }}",
  "images": ["{{ $json.image_url }}"],
  "tags": {{ $json.tags }},
  "location": "线上"
}
```

### 场景 2: 批量发布预先准备的内容

#### 工作流结构
```
1. Read File (读取 CSV/JSON)
   ↓
2. Split In Batches (分批处理)
   ↓
3. HTTP Request (发布到小红书)
   ↓
4. Wait (等待间隔，避免限流)
   ↓
5. Loop (循环处理下一批)
```

### 场景 3: 定时获取笔记数据并生成报表

#### 工作流结构
```
1. Schedule Trigger (每天 9:00)
   ↓
2. HTTP Request (获取笔记列表)
   ↓
3. Function (数据处理)
   ↓
4. HTTP Request (获取每篇笔记的详细数据)
   ↓
5. Spreadsheet File (生成 Excel)
   ↓
6. Send Email (发送报表)
```

## n8n HTTP Request 节点通用配置

### 基本认证（如果 API 需要）

如果小红书 API 需要认证：

**认证类型**: Header Auth
```json
{
  "name": "Authorization",
  "value": "Bearer YOUR_API_TOKEN"
}
```

或使用 **Basic Auth**:
- Username: 你的用户名
- Password: 你的密码/令牌

### 错误处理

在 HTTP Request 节点的 **Error Handling** 中：

**Retry On Fail**: 启用
- **Max Tries**: 3
- **Wait Between Tries**: 1000ms

**Continue On Fail**: 根据需要启用
- 如果希望失败后继续处理其他项目，启用此选项

### 响应处理

**Response Format**: JSON

在后续的 **Function** 节点中处理响应：

```javascript
// 检查 API 响应状态
const response = $input.all()[0].json;

if (response.success) {
  return [{
    json: {
      status: "published",
      note_id: response.data.note_id,
      url: response.data.url,
      timestamp: new Date().toISOString()
    }
  }];
} else {
  throw new Error(`发布失败: ${response.message}`);
}
```

## 常见问题处理

### Q1: 网络连接失败

**问题**: `ECONNREFUSED` 或 `timeout`

**解决方案**:
1. 确认 xhs-api 容器正在运行: `docker ps | grep xhs-api`
2. 检查网络配置，尝试使用服务器 IP 而非容器名
3. 测试端口是否可访问: `curl http://101.43.149.208:3000/health`

### Q2: 图片上传失败

**问题**: 图片 URL 无法访问或格式不对

**解决方案**:
1. 确保图片 URL 是公网可访问的
2. 检查图片格式是否支持 (JPG, PNG, WEBP)
3. 图片大小是否符合要求 (通常 < 5MB)

### Q3: 发布频率限制

**问题**: API 返回 `rate limit exceeded`

**解决方案**:
在批量发布工作流中添加 **Wait** 节点：
- **Wait Time**: 60 秒（根据 API 限制调整）

### Q4: 内容审核失败

**问题**: 内容包含敏感词或违规内容

**解决方案**:
1. 在发布前添加内容审核节点
2. 使用关键词过滤
3. 人工审核确认后再发布

## API 调试技巧

### 1. 使用 Postman/Apifox 测试

在开发 n8n 工作流前，先用 API 工具测试：

```bash
# 测试 API 健康状态
curl http://101.43.149.208:3000/health

# 测试发布接口
curl -X POST http://101.43.149.208:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -d '{
    "title": "测试笔记",
    "content": "这是一条测试内容",
    "tags": ["测试"]
  }'
```

### 2. 在 n8n 中启用日志

在 HTTP Request 节点的输出中查看：
- **Status Code**: 响应状态码
- **Headers**: 响应头
- **Body**: 响应内容

### 3. 保存请求和响应日志

添加 **Write File** 节点保存日志：

```javascript
// Function 节点
const logData = {
  timestamp: new Date().toISOString(),
  request: $node["HTTP Request"].json,
  response: $input.all()[0].json
};

return [{
  json: {
    filename: `/local_files/outputs/logs/xhs-api-${Date.now()}.json`,
    data: JSON.stringify(logData, null, 2)
  }
}];
```

## 最佳实践

1. **渐进式测试**: 先测试单个笔记发布，成功后再批量处理
2. **数据备份**: 发布前备份内容，失败时可重试
3. **监控告警**: 配置失败通知（邮件/企业微信）
4. **定期检查**: 定期检查 API 服务状态和日志
5. **版本控制**: 导出 n8n 工作流 JSON，使用 Git 管理

## 参考资源

- 小红书 API 官方文档: [待补充具体文档链接]
- xhs-tools 项目地址: https://github.com/donney521/xhs-tools (推测)
- n8n HTTP Request 文档: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.httprequest/
