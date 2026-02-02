# 小红书 Cookie 认证测试指南

## 📋 你的 Cookie 信息

**已提取的 Cookie**（已保存到工作流模板中）:
```
abRequestId=e09c41c5-035c-5336-a4d9-9614cb6cf2cc; xsecappid=xhs-pc-web; a1=19b3190f7fd...
```

**提取时间**: 2026-01-30 09:24

---

## 🚀 快速测试步骤

### 方法 1: 使用 n8n 导入工作流（最简单）

1. **登录 n8n**
   ```
   http://101.43.149.208:5678
   ```

2. **导入工作流**
   - 点击右上角 "+" → "Import from File"
   - 选择文件：`c:\Users\Administrator\Desktop\n8n\workflows\xiaohongshu-publish-cookie-test.json`
   - 点击 "Import"

3. **执行测试**
   - 点击右上角 "Execute Workflow"
   - 查看结果

**预期成功结果**：
```json
{
  "success": true,
  "data": {
    "note_id": "...",
    "url": "..."
  }
}
```

---

### 方法 2: 使用 curl 命令测试（通过 iflow）

```bash
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: abRequestId=e09c41c5-035c-5336-a4d9-9614cb6cf2cc; xsecappid=xhs-pc-web; a1=19b3190f7fdgrk1y1cogfoua4xvwo440u14gw4vz750000380620; webId=a0dec725981ed96115c26cd361a2aec5; gid=yjDqyjyyyK70yjDqyj8iWy4hifkFTyvySlki4uWl704Chk28El448E888qY8KJ88df0JyJWK; webBuild=5.8.0; acw_tc=0ad583db17697352868503093ed4cce7273081ccb89c9ee481e51dc60aad63; websectiga=7750c37de43b7be9de8ed9ff8ea0e576519e8cd2157322eb972ecb429a7735d4; sec_poison_id=ec3ebc90-0a1f-414c-9e84-24588515c3f3; loadts=1769736190822; unread={%22ub%22:%2264145652000000000703b269%22%2C%22ue%22:%2263e4d5ce0000000008023989%22%2C%22uc%22:19}; web_session=040069b82155fc9b04e15740493b4b7536025f; id_token=VjEAALoA+yV1ijzXPsBYq+RR7nca4dOqh8PjMkQdOPam47rbWqMA/OT5UHheg7v7vWOa/ob4vkK6WmhJA4JqcUZCiV1xBYKQuLczCt47EC4/fHjD5oENQkEcU61F7kf8PvjcFM97" \
  -d '{
    "platform": "rednote",
    "title": "测试笔记",
    "content": "这是一条测试内容",
    "tags": ["测试"]
  }'
```

---

## 📝 n8n 手动配置步骤（如果不导入 JSON）

### 节点 1: Manual Trigger
- 添加 "Manual Trigger" 节点
- 不需要配置

---

### 节点 2: Set - 设置内容和 Cookie

**在 Set 节点中添加以下字段**：

| 名称 | 值 |
|------|-----|
| `xhs_cookie` | 你的完整 Cookie 字符串（见上方） |
| `title` | `n8n 自动发布测试 ✨` |
| `content` | `这是通过 Cookie 认证发布的测试内容！` |
| `tags` | `["测试", "自动化"]` |

**JSON 模式配置**：
```json
{
  "xhs_cookie": "abRequestId=e09c41c5-035c-5336-a4d9-9614cb6cf2cc; xsecappid=xhs-pc-web; a1=19b3190f7fdgrk1y1cogfoua4xvwo440u14gw4vz750000380620; webId=a0dec725981ed96115c26cd361a2aec5; gid=yjDqyjyyyK70yjDqyj8iWy4hifkFTyvySlki4uWl704Chk28El448E888qY8KJ88df0JyJWK; webBuild=5.8.0; acw_tc=0ad583db17697352868503093ed4cce7273081ccb89c9ee481e51dc60aad63; websectiga=7750c37de43b7be9de8ed9ff8ea0e576519e8cd2157322eb972ecb429a7735d4; sec_poison_id=ec3ebc90-0a1f-414c-9e84-24588515c3f3; loadts=1769736190822; unread={%22ub%22:%2264145652000000000703b269%22%2C%22ue%22:%2263e4d5ce0000000008023989%22%2C%22uc%22:19}; web_session=040069b82155fc9b04e15740493b4b7536025f; id_token=VjEAALoA+yV1ijzXPsBYq+RR7nca4dOqh8PjMkQdOPam47rbWqMA/OT5UHheg7v7vWOa/ob4vkK6WmhJA4JqcUZCiV1xBYKQuLczCt47EC4/fHjD5oENQkEcU61F7kf8PvjcFM97",
  "title": "n8n 自动发布测试 ✨",
  "content": "这是通过 Cookie 认证发布的测试内容！",
  "tags": ["测试", "自动化"]
}
```

---

### 节点 3: HTTP Request - 发布笔记

**基础配置**：
- **Method**: POST
- **URL**: `http://xhs-api:3000/api/note/publish`
- **Authentication**: None

**Headers**：
```json
{
  "Content-Type": "application/json",
  "Cookie": "={{ $json.xhs_cookie }}"
}
```

**Body** (JSON)：
```json
{
  "platform": "rednote",
  "title": "={{ $json.title }}",
  "content": "={{ $json.content }}",
  "tags": "={{ $json.tags }}"
}
```

**Options**：
- **Timeout**: 30000

---

## ✅ 验证步骤

### 1. 检查 n8n 响应

**成功标志** ✅：
```json
{
  "statusCode": 200,
  "body": {
    "success": true,
    "data": {
      "note_id": "xxx",
      "url": "https://..."
    }
  }
}
```

### 2. 在小红书 APP 中验证

1. 打开小红书 APP
2. 进入 "我" → "笔记"
3. 查看是否有新发布的测试笔记

---

## ❌ 可能的错误和解决方案

### 错误 1: 401 Unauthorized

**原因**：Cookie 无效或已过期

**解决**：
1. 重新登录小红书创作者平台
2. 提取新的 Cookie
3. 更新工作流中的 `xhs_cookie` 值

---

### 错误 2: 404 Not Found

**原因**：API 端点不存在

**检查**：
1. 确认 xhs-api 容器正在运行：`docker ps | grep xhs-api`
2. 测试 API 健康检查：`curl http://localhost:3000/api/health`
3. 查看容器日志：`docker logs xhs-api --tail 50`

**可能的 API 端点变化**：
- `/api/note/publish` → `/api/content/publish`
- 或其他路径

---

### 错误 3: 400 Bad Request

**原因**：请求参数格式错误

**检查**：
1. 确认 `tags` 是数组格式：`["标签1", "标签2"]`
2. 检查 JSON 格式是否正确
3. 查看返回的错误信息中是否有缺少必填字段的提示

---

### 错误 4: ECONNREFUSED

**原因**：无法连接到 xhs-api

**解决**：
1. 检查 Docker 网络：`docker network ls`
2. 确认两个容器在同一网络：`docker network inspect n8n_default`
3. 或使用服务器 IP：`http://101.43.149.208:3000/api/note/publish`

---

## 📊 测试结果记录

**测试时间**: _______________

**测试结果**:
- [ ] ✅ 成功发布
- [ ] ❌ 失败

**错误信息**（如有）:
```
（粘贴错误信息）
```

**发布的笔记 ID**（如成功）: _______________

**验证截图**（可选）: _______________

---

## 🔄 下一步

### 如果测试成功 ✅

1. **保存工作流**
   - 重命名为 "小红书自动发布 - Cookie"
   - 点击 Save

2. **修改发布内容**
   - 在 Set 节点中修改 `title`、`content`、`tags`
   - 或从文件/数据库读取内容

3. **添加定时触发**
   - 删除 Manual Trigger
   - 添加 Schedule Trigger
   - 设置定时规则（如每天 9:00）

4. **扩展功能**
   - 添加 AI 生成内容节点
   - 添加图片生成/上传
   - 添加发布结果通知

---

### 如果测试失败 ❌

1. **记录完整错误信息**
2. **检查上述故障排查部分**
3. **提供以下信息以便诊断**:
   - 错误代码和消息
   - n8n 节点输出
   - xhs-api 容器日志

---

## 💾 Cookie 管理建议

### 环境变量方式（推荐）

**编辑 `.env` 文件**：
```bash
XHS_COOKIE="你的完整Cookie字符串"
```

**编辑 `compose.yaml`**：
```yaml
services:
  n8n:
    environment:
      - XHS_COOKIE=${XHS_COOKIE}
```

**在 n8n Set 节点中引用**：
```json
{
  "xhs_cookie": "={{ $env.XHS_COOKIE }}",
  "title": "测试标题"
}
```

**优点**：
- ✅ 更安全
- ✅ 易于更新
- ✅ 多个工作流共用

---

## 📚 相关文档

- [Cookie 认证完整指南](./xiaohongshu-cookie-auth-guide.md)
- [n8n 快速开始](./n8n-xiaohongshu-quickstart.md)
- [API 端点文档](./xiaohongshu-api-endpoints.md)
- [故障排查指南](./xiaohongshu-api-testing-guide.md)

---

**祝测试成功！** 🎉

如有问题，请保存错误信息并告诉我！
