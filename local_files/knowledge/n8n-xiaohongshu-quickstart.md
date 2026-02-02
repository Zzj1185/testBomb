# 最简单的小红书发布配置 - 复制即用

> [!IMPORTANT]
> **推荐使用 Cookie 认证方案**
> 
> 由于浏览器自动化登录存在稳定性问题，我们推荐使用 **Cookie 认证**方式。
> 这个方法更简单、更稳定！完整指南请查看：[Cookie 认证指南](./xiaohongshu-cookie-auth-guide.md)

## 🎯 使用方法

1. 登录你的 n8n：`http://101.43.149.208:5678`
2. 创建新工作流
3. 按照下面的步骤添加节点
4. **复制粘贴我给的配置**
5. 修改你的 Cookie 和内容
6. 点击测试

---

## 📋 方式 1: Cookie 认证（推荐 ⭐）

### 前置步骤：获取 Cookie

1. **登录小红书创作者平台**：https://creator.xiaohongshu.com/
2. **打开开发者工具**（按 F12）
3. **切换到 Network 标签**
4. **刷新页面**（Ctrl+R）
5. **点击任意请求，找到 Request Headers 中的 Cookie**
6. **复制整个 Cookie 字符串**

详细步骤请参考：[Cookie 提取指南](./xiaohongshu-cookie-auth-guide.md#步骤-2-提取-cookie)

---

### 节点 1: Manual Trigger

**添加方式**：
1. 点击画布的 "+"
2. 搜索 "Manual Trigger"
3. 添加（不需要配置）

---

### 节点 2: Set - 设置发布内容

**添加方式**：
1. 点击 Manual Trigger 右侧的 "+"
2. 搜索 "Set"
3. 添加

**配置**（JSON 模式）：

```json
{
  "xhs_cookie": "从浏览器复制的完整Cookie字符串",
  "title": "测试笔记标题 ✨",
  "content": "这是测试内容，发布成功后可以删除～",
  "tags": ["测试", "n8n自动化"]
}
```

---

### 节点 3: HTTP Request - 发布笔记（使用 Cookie）

**添加方式**：
1. 继续点击 "+"
2. 搜索 "HTTP Request"
3. 添加

**配置**：

**基础设置**:
- **Authentication**: None
- **Method**: POST
- **URL**: `http://xhs-api:3000/api/note/publish`

**Headers** 👈 **关键配置**：
```json
{
  "Content-Type": "application/json",
  "Cookie": "={{ $json.xhs_cookie }}"
}
```

**Body** - 选择 "JSON"，输入：
```json
{
  "platform": "rednote",
  "title": "={{ $json.title }}",
  "content": "={{ $json.content }}",
  "tags": "={{ $json.tags }}"
}
```

**Options**:
- **Timeout**: 30000
- **Retry On Fail**: ✅ 启用
  - Max Tries: 2
  - Wait Between Tries: 2000

---

## 📋 方式 2: 浏览器自动化登录（备选）

> [!WARNING]
> 此方法目前存在稳定性问题（`.login-container` 元素选择器超时）。
> 建议优先使用 Cookie 认证方式。

### 节点 1: Manual Trigger

**添加方式**：
1. 点击画布的 "+"
2. 搜索 "Manual Trigger"
3. 添加（不需要配置）

---

### 节点 2: Set - 设置发布内容

**添加方式**：
1. 点击 Manual Trigger 右侧的 "+"
2. 搜索 "Set"
3. 添加

**配置（点击节点后）**：

点击 "Add Value" 按钮，添加以下字段：

| Name | Value |
|------|-------|
| `xhs_username` | `你的小红书账号` |
| `xhs_password` | `你的小红书密码` |
| `title` | `测试笔记标题 ✨` |
| `content` | `这是测试内容，发布成功后可以删除～` |
| `tags` | `["测试"]` |

> [!IMPORTANT]
> **`tags` 字段需要用 JSON 格式**：点击字段旁边的表达式按钮，输入 `["测试", "标签2"]`

**或者直接用 JSON 模式**（更快）：

```json
{
  "xhs_username": "你的小红书账号",
  "xhs_password": "你的小红书密码",
  "title": "测试笔记标题 ✨",
  "content": "这是测试内容，发布成功后可以删除～",
  "tags": ["测试"]
}
```

---

### 节点 3: HTTP Request - 登录小红书

**添加方式**：
1. 继续点击 "+"
2. 搜索 "HTTP Request"
3. 添加

**配置**：

**基础设置**:
- **Authentication**: None
- **Method**: POST
- **URL**: `http://xhs-api:3000/api/auth/login`

**Headers** - 点击 "Add Parameter" → "Headers"：
```json
{
  "Content-Type": "application/json"
}
```

**Body** - 选择 "JSON"，输入：
```json
{
  "username": "={{ $json.xhs_username }}",
  "password": "={{ $json.xhs_password }}",
  "platform": "rednote"
}
```

> [!TIP]
> **n8n 表达式语法**：`={{ $json.字段名 }}` 用来引用上一个节点的数据

**Options** - 展开 Options 部分：
- **Timeout**: 10000

---

### 节点 4: HTTP Request - 发布笔记

**添加方式**：
1. 继续点击 "+"
2. 搜索 "HTTP Request"
3. 添加

**配置**：

**基础设置**:
- **Authentication**: None
- **Method**: POST
- **URL**: `http://xhs-api:3000/api/content/publish`

**Headers**:
```json
{
  "Content-Type": "application/json"
}
```

**Body** - 选择 "JSON"，输入：
```json
{
  "platform": "rednote",
  "title": "={{ $node['Set'].json.title }}",
  "content": "={{ $node['Set'].json.content }}",
  "tags": "={{ $node['Set'].json.tags }}"
}
```

> [!NOTE]
> 注意这里用 `$node['Set'].json.字段名` 来引用 Set 节点的数据

**Options**:
- **Timeout**: 30000
- **Retry On Fail**: ✅ 启用
  - Max Tries: 2
  - Wait Between Tries: 2000

---

## 🚀 测试步骤

### 1. 修改配置

在 **Set 节点**中：
- 把 `xhs_username` 和 `xhs_password` 改成**你的真实账号**
- 修改 `title` 和 `content` 为你想发布的内容

### 2. 执行测试

点击右上角的 **"Execute Workflow"** 按钮

### 3. 查看结果

**成功的话**：
- 最后一个节点会显示绿色 ✅
- 在输出中看到发布结果
- 去小红书 APP 检查是否发布成功

**失败的话**：
- 节点会显示红色 ❌
- 点击节点查看错误信息
- 告诉我错误，我帮你解决

---

## 📝 保存工作流

测试成功后：
1. 点击左上角工作流名称
2. 重命名为：`手动发布小红书笔记`
3. 点击右上角 **Save** 保存

---

## ⏰ 改为定时发布（可选）

如果测试成功，想改成定时发布：

### 步骤 1: 删除 Manual Trigger
点击 Manual Trigger 节点，按删除键

### 步骤 2: 添加 Schedule Trigger
1. 点击 Set 节点左侧的 "+"
2. 搜索 "Schedule Trigger"
3. 添加并配置：

**配置**:
- **Trigger Interval**: Cron
- **Cron Expression**: `0 9 * * *` （每天早上9点）
- **Timezone**: Asia/Shanghai

### 步骤 3: 修改内容来源

如果要每次发布不同内容，可以：
- 从文件读取
- 使用 AI 生成
- 从数据库获取

---

## 💡 简化版 - 如果 n8n 支持导入 JSON

如果你的 n8n 支持导入工作流 JSON，我可以给你一个**完整的 JSON 文件**，你直接导入就能用！

需要的话告诉我！

---

## ❓ 可能的问题

### Q: 登录失败

**检查**：
1. 账号密码是否正确
2. 是否是小红书创作者平台账号
3. 查看错误信息具体是什么

### Q: 发布失败

**检查**：
1. 登录是否成功（查看第一个 HTTP Request 的输出）
2. 内容是否符合小红书规范
3. 检查返回的错误代码

### Q: 表达式不工作

**检查**：
1. 确保表达式用 `={{ }}` 包裹
2. 字段名大小写要一致
3. JSON 格式要正确

---

## 🎉 成功后

告诉我测试结果！我可以帮你：
1. 添加更多功能（AI 生成内容、批量发布等）
2. 优化工作流
3. 添加错误处理和日志
4. 设置定时任务

现在开始试试吧！有问题随时问我 😊
