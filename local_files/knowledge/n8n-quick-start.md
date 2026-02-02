# n8n 快速测试：连接小红书 API

## 第一步：创建测试工作流

1. 访问你的 n8n: **http://101.43.149.208:5678**
2. 使用用户名 `mushroom` 和密码登录
3. 点击 **"New Workflow"** 创建新工作流

---

## 第二步：添加节点

### 1️⃣ 添加 Manual Trigger

- 点击画布上的 **"+"** 按钮
- 搜索并选择 **"Manual Trigger"**
- 这个节点用于手动触发工作流测试

### 2️⃣ 添加 HTTP Request 节点

- 点击 Manual Trigger 节点右侧的 **"+"**
- 搜索并选择 **"HTTP Request"**

---

## 第三步：配置 HTTP Request 节点

### 基础设置

点击 HTTP Request 节点进入配置界面：

**Authentication**:
- 选择：`None`（我们手动添加 Header）

**Method**:
- 选择：`GET`

**URL**:
```
http://xhs-api:3000/
```

### 添加 Headers

点击 **"Add Parameter"** → 选择 **"Headers"**

添加两个 Header：

| Name | Value |
|------|-------|
| `X-API-Key` | `nico123` |
| `Content-Type` | `application/json` |

**具体操作**:
1. 点击 "Add Header"
2. Name 填写：`X-API-Key`
3. Value 填写：`nico123`
4. 再次点击 "Add Header"
5. Name 填写：`Content-Type`
6. Value 填写：`application/json`

---

## 第四步：执行测试

1. 点击节点配置界面右上角的 **"Execute Node"** 按钮
2. 或者点击工作流右上角的 **"Execute Workflow"** 按钮

### 预期结果

✅ **成功**的响应会显示：
```json
{
  "status": "ok",
  "message": "xhs-tools API is running",
  "endpoints": [...]
}
```

或类似的成功响应。

❌ **如果失败**，会显示错误信息：
- `401 Unauthorized` → API Key 错误
- `ECONNREFUSED` → 网络连接问题
- `timeout` → 服务未响应

---

## 第五步：查看响应

成功执行后：

1. 点击 HTTP Request 节点
2. 查看 **"Output"** 标签页
3. 你会看到完整的 API 响应数据

**查看内容**:
- **JSON** 标签：格式化的 JSON 响应
- **Table** 标签：表格形式的数据
- **Binary** 标签：如果有二进制数据（图片等）

---

## 常见配置示例

### 测试获取 API 文档

```
Method: GET
URL: http://xhs-api:3000/docs
Headers:
  X-API-Key: nico123
```

### 测试发布笔记（示例）

```
Method: POST
URL: http://xhs-api:3000/api/note/publish
Headers:
  X-API-Key: nico123
  Content-Type: application/json
Body (JSON):
{
  "title": "测试笔记",
  "content": "这是一条测试内容",
  "tags": ["测试"]
}
```

---

## 调试技巧

### 1. 查看完整请求信息

在 HTTP Request 节点的输出中：
- 点击节点
- 查看 **"Input"** 标签页：查看发送的请求
- 查看 **"Output"** 标签页：查看收到的响应

### 2. 启用错误输出

在节点设置中：
- 点击节点右上角的 **三点菜单** (⋮)
- 选择 **"Settings"**
- 启用 **"Continue On Fail"**
- 这样即使请求失败，工作流也会继续执行

### 3. 添加日志节点

在 HTTP Request 后添加 **"Set"** 节点来记录数据：
```json
{
  "timestamp": "={{ $now }}",
  "status": "={{ $json.statusCode }}",
  "response": "={{ $json }}"
}
```

---

## 保存工作流

1. 点击左上角工作流名称（默认 "My workflow"）
2. 重命名为：`测试小红书API`
3. 点击右上角 **"Save"** 按钮保存

---

## 下一步

测试成功后，你可以：

1. **探索 API 端点**：查看 xhs-api 提供的所有功能
2. **构建自动化流程**：参考 [`n8n-workflow-templates.md`](file:///c:/Users/Administrator/Desktop/n8n/local_files/knowledge/n8n-workflow-templates.md)
3. **添加 AI 节点**：集成 OpenAI 生成内容
4. **设置定时触发**：自动化发布流程

祝你使用愉快！🚀
