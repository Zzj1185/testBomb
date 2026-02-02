# n8n 工作流模板库

这个文档收集了常用的 n8n 工作流模板，可以作为开发新工作流的参考。

## 模板 1: AI 自动生成小红书笔记并发布

### 功能描述
- 每天定时触发
- 根据主题使用 AI 生成文案
- 使用 AI 生成配图
- 自动发布到小红书
- 保存发布记录

### 节点列表

```mermaid
graph LR
    A[Schedule Trigger] --> B[Set Variables]
    B --> C[OpenAI - 生成标题]
    C --> D[OpenAI - 生成正文]
    D --> E[DALL-E - 生成图片]
    E --> F[HTTP Request - 发布]
    F --> G[Write File - 保存记录]
    F --> H{发布成功?}
    H -->|是| I[Send Email - 成功通知]
    H -->|否| J[Send Email - 失败告警]
```

### 详细配置

#### 1. Schedule Trigger
- **Trigger Interval**: Cron
- **Cron Expression**: `0 9 * * *` (每天 9:00)
- **Timezone**: Asia/Shanghai

#### 2. Set Variables (设置主题和参数)
**Type**: Set
**Values**:
```json
{
  "topic": "职场女性的工作生活平衡",
  "style": "温暖、鼓励、实用",
  "target_audience": "25-35岁职场女性"
}
```

#### 3. OpenAI - 生成标题
**Model**: gpt-4 或 gpt-3.5-turbo
**Prompt**:
```
你是一位小红书爆款标题创作专家。请根据以下主题生成1个吸引人的小红书笔记标题：

主题：{{ $json.topic }}
目标受众：{{ $json.target_audience }}

要求：
1. 标题长度15-25字
2. 包含emoji表情符号
3. 能引起共鸣和点击欲望
4. 不要使用过度营销的词汇

只返回标题文本，不要其他内容。
```

#### 4. OpenAI - 生成正文
**Model**: gpt-4 或 gpt-3.5-turbo
**Prompt**:
```
你是一位小红书内容创作者。请根据以下信息生成小红书笔记正文：

标题：{{ $node["OpenAI - 生成标题"].json.message.content }}
主题：{{ $json.topic }}
风格：{{ $json.style }}
目标受众：{{ $json.target_audience }}

要求：
1. 正文300-500字
2. 分段清晰，每段不超过3行
3. 适当使用emoji
4. 语气轻松、真诚
5. 包含实用的建议或干货
6. 结尾引导互动

格式：
- 开头：引入话题，引起共鸣
- 中间：3-5个要点
- 结尾：总结+互动问题
```

#### 5. DALL-E - 生成图片
**Model**: dall-e-3
**Size**: 1024x1024
**Quality**: standard
**Prompt Expression**:
```javascript
`创建一张配合以下小红书笔记的插图：

标题：${ $node["OpenAI - 生成标题"].json.message.content }

风格要求：
- 温暖明亮的色调
- 简洁现代的设计
- 女性职场场景
- 适合小红书平台审美
- 不要包含任何文字`
```

#### 6. HTTP Request - 发布到小红书
**Method**: POST
**URL**: `http://101.43.149.208:3000/api/note/publish`
**Headers**:
```json
{
  "Content-Type": "application/json"
}
```
**Body**:
```json
{
  "title": "{{ $node['OpenAI - 生成标题'].json.message.content }}",
  "content": "{{ $node['OpenAI - 生成正文'].json.message.content }}",
  "images": ["{{ $node['DALL-E - 生成图片'].json.data[0].url }}"],
  "tags": ["职场", "女性成长", "工作生活平衡"]
}
```

#### 7. Write File - 保存记录
**File Path Expression**:
```javascript
`/local_files/outputs/xiaohongshu/publish-log-${new Date().toISOString().split('T')[0]}.json`
```
**Data Expression**:
```javascript
JSON.stringify({
  date: new Date().toISOString(),
  title: $node['OpenAI - 生成标题'].json.message.content,
  content: $node['OpenAI - 生成正文'].json.message.content,
  image_url: $node['DALL-E - 生成图片'].json.data[0].url,
  publish_result: $json,
  status: $json.success ? 'success' : 'failed'
}, null, 2)
```

---

## 模板 2: 本地图片批量处理并上传

### 功能描述
- 监控本地文件夹
- 自动压缩/调整图片大小
- 添加水印
- 上传到图床
- 返回可用的 URL

### 节点列表

```mermaid
graph LR
    A[Local File Trigger] --> B[Read Files]
    B --> C[Function - 检查格式]
    C --> D[Edit Image - 压缩]
    D --> E[Edit Image - 水印]
    E --> F[HTTP Request - 上传]
    F --> G[Write File - 保存URL]
    G --> H[Move File - 归档]
```

### 关键节点配置

#### Local File Trigger
**Trigger On**: File Added
**Watch Path**: `/local_files/inputs/*.{jpg,png,jpeg}`

#### Function - 检查和准备
```javascript
const items = $input.all();
const validImages = [];

for (const item of items) {
  const filename = item.binary.data.fileName;
  const ext = filename.split('.').pop().toLowerCase();
  
  if (['jpg', 'jpeg', 'png', 'webp'].includes(ext)) {
    validImages.push({
      json: {
        filename: filename,
        size: item.binary.data.fileSize,
        path: item.json.path
      },
      binary: item.binary
    });
  }
}

return validImages;
```

---

## 模板 3: 每日内容灵感收集器

### 功能描述
- 从多个来源收集内容（RSS、微博热搜、知乎热榜）
- AI 分析和总结
- 生成内容灵感文档
- 发送到邮箱

### 节点列表

```mermaid
graph LR
    A[Schedule - 早8点] --> B[RSS Feed - 行业新闻]
    A --> C[HTTP - 微博热搜]
    A --> D[HTTP - 知乎热榜]
    B --> E[Merge]
    C --> E
    D --> E
    E --> F[Function - 数据清洗]
    F --> G[OpenAI - 生成总结]
    G --> H[Markdown - 格式化]
    H --> I[Write File]
    I --> J[Send Email]
```

---

## 模板 4: 用户留言自动回复（智能客服）

### 功能描述
- Webhook 接收用户消息
- 检索知识库相关内容
- AI 生成回复
- 返回响应

### 节点列表

```mermaid
graph LR
    A[Webhook] --> B[Function - 解析消息]
    B --> C[Read File - 读取FAQ]
    C --> D[OpenAI Embeddings - 向量搜索]
    D --> E[OpenAI Chat - 生成回复]
    E --> F[Function - 格式化响应]
    F --> G[Respond to Webhook]
    E --> H[Write File - 保存对话]
```

---

## 模板 5: 定期数据报表生成

### 功能描述
- 定时从数据库/API 获取数据
- 数据分析和计算
- 生成可视化图表
- 生成 Excel 报表
- 发送给相关人员

### 节点列表

```mermaid
graph LR
    A[Schedule - 每周一9点] --> B[HTTP - 获取笔记数据]
    B --> C[Function - 数据分组]
    C --> D[Function - 计算指标]
    D --> E[QuickChart - 生成图表]
    E --> F[Spreadsheet - 生成Excel]
    F --> G[Send Email - 发送报表]
```

### 关键代码片段

#### Function - 数据分组和计算
```javascript
const items = $input.all();
const data = items.map(item => item.json);

// 按日期分组
const groupedByDate = {};
data.forEach(note => {
  const date = note.created_at.split('T')[0];
  if (!groupedByDate[date]) {
    groupedByDate[date] = [];
  }
  groupedByDate[date].push(note);
});

// 计算每日指标
const dailyStats = Object.keys(groupedByDate).map(date => {
  const notes = groupedByDate[date];
  return {
    date: date,
    posts_count: notes.length,
    total_views: notes.reduce((sum, n) => sum + n.views, 0),
    total_likes: notes.reduce((sum, n) => sum + n.likes, 0),
    avg_engagement: (notes.reduce((sum, n) => sum + n.likes + n.comments, 0) / notes.length).toFixed(2)
  };
});

// 总体统计
const totalStats = {
  total_posts: data.length,
  total_views: data.reduce((sum, n) => sum + n.views, 0),
  total_likes: data.reduce((sum, n) => sum + n.likes, 0),
  avg_views_per_post: (data.reduce((sum, n) => sum + n.views, 0) / data.length).toFixed(0),
  best_post: data.sort((a, b) => b.views - a.views)[0]
};

return [{
  json: {
    daily_stats: dailyStats,
    total_stats: totalStats,
    period: `${dailyStats[0].date} - ${dailyStats[dailyStats.length - 1].date}`
  }
}];
```

---

## 通用技巧和最佳实践

### 1. 错误处理模式

在关键节点启用 **Continue On Fail** 并添加错误处理分支：

```mermaid
graph LR
    A[Task Node] -->|Success| B[Next Step]
    A -->|Error| C[IF Node - 检查错误]
    C -->|可重试| D[Wait + Retry]
    C -->|致命错误| E[Send Alert]
```

### 2. 数据验证

在处理前添加验证节点：

```javascript
// Function 节点示例
const item = $input.all()[0].json;

// 必填字段验证
const required = ['title', 'content'];
const missing = required.filter(field => !item[field]);

if (missing.length > 0) {
  throw new Error(`缺少必填字段: ${missing.join(', ')}`);
}

// 长度验证
if (item.title.length > 50) {
  throw new Error('标题不能超过50个字符');
}

return [$input.all()[0]];
```

### 3. 限流和延迟

批量处理时添加延迟：

```javascript
// Function 节点中
const batchIndex = $node["Split In Batches"].context.currentRunIndex;

// 每5条休息1秒
if (batchIndex > 0 && batchIndex % 5 === 0) {
  await new Promise(resolve => setTimeout(resolve, 1000));
}

return $input.all();
```

### 4. 日志记录

统一的日志节点模板：

```javascript
const logEntry = {
  timestamp: new Date().toISOString(),
  workflow: $workflow.name,
  execution_id: $execution.id,
  node: $node.name,
  data: $json,
  status: 'success'
};

// 保存到日志文件
return [{
  json: {
    path: `/local_files/outputs/logs/${new Date().toISOString().split('T')[0]}.jsonl`,
    content: JSON.stringify(logEntry) + '\n',
    append: true
  }
}];
```

## 下一步

选择一个模板开始构建你的第一个工作流，根据实际需求进行调整！
