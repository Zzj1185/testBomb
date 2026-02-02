# 服务器配置信息

## 基本信息

- **服务器类型**: 腾讯云轻量应用服务器
- **n8n 版本**: 2.44
- **服务器 IP**: 101.43.149.208
- **n8n 端口**: 5678
- **访问地址**: http://101.43.149.208:5678/

## n8n 服务配置 (compose.yaml)

```yaml
version: '3.7'
services:
  n8n:
    image: n8nio/n8n
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=mushroom
      - N8N_BASIC_AUTH_PASSWORD=n8n.shijiA1
      - N8N_SECURE_COOKIE=false
      - WEBHOOK_URL=http://101.43.149.208:5678/
      - GENERIC_TIMEZONE=Asia/Shanghai
      - TZ=Asia/Shanghai
    volumes:
      - ./n8n_data:/home/node/.n8n
    restart: unless-stopped
```

### 关键配置说明

| 配置项 | 值 | 说明 |
|-------|-----|------|
| `N8N_BASIC_AUTH_USER` | mushroom | 登录用户名 |
| `N8N_BASIC_AUTH_PASSWORD` | n8n.shijiA1 | 登录密码 |
| `WEBHOOK_URL` | http://101.43.149.208:5678/ | Webhook 回调地址 |
| `GENERIC_TIMEZONE` | Asia/Shanghai | 时区设置 |

## 小红书 API 服务 (docker-compose.yml)

```yaml
xhs-api:
  image: donney521/xhs-tools-amd64
  container_name: xhs-api
  restart: always
  ports:
    - "3000:3000"
```

### API 访问信息

- **容器名称**: xhs-api
- **镜像**: donney521/xhs-tools-amd64
- **端口**: 3000
- **本地访问**: http://localhost:3000 (服务器内部)
- **外网访问**: http://101.43.149.208:3000 (如果端口已开放)

> [!NOTE]
> **认证配置**: 认证已禁用，可直接访问！
> 
> - ✅ **认证状态**: 已禁用（`REDNOTE_AUTH_DISABLED=true`）
> - ✅ **环境变量**: `REDNOTE_AK=nico123`
> - ✅ **访问方式**: 无需 API Key，直接访问即可
> - 🔧 **配置修改**: iflow 已修改认证中间件，支持本地验证

### 实际诊断结果（2026-01-29 已解决）

✅ **服务状态**: 正常运行（版本 0.2.3）  
✅ **网络连通**: n8n 和 xhs-api 在同一 Docker 网络 `n8n_default`  
✅ **端口监听**: 正常监听 3000 端口  
✅ **认证配置**: 已禁用，可直接访问  
✅ **健康检查**: `http://xhs-api:3000/api/health` 返回 200 OK

## 在 n8n 中使用小红书 API

> [!IMPORTANT]
> **实际容器名称**: n8n 容器的实际名称是 `n8n-n8n-1`（不是 `n8n`）

### HTTP Request 节点配置

**基础设置**:
1. **Method**: 根据 API 文档选择 (GET/POST 等)
2. **URL**: `http://xhs-api:3000/api/端点路径`
   - ✅ 在 n8n 容器内部使用容器名 `xhs-api` 访问（推荐）
   - 或使用 `http://101.43.149.208:3000`（也可以）

**Headers** (可选):
```json
{
  "Content-Type": "application/json"
}
```

> [!TIP]
> 认证已禁用，无需添加 API Key！直接访问即可。

### 测试健康检查

```
URL: http://xhs-api:3000/api/health
Method: GET
预期响应: 200 OK
```

### 完整示例配置

```json
{
  "method": "POST",
  "url": "http://xhs-api:3000/api/note/publish",
  "headers": {
    "Content-Type": "application/json"
  },
  "body": {
    "title": "测试笔记",
    "content": "这是测试内容",
    "tags": ["测试"]
  }
}
```

## 网络连接说明

### Docker Network

✅ **当前状态**: n8n 和 xhs-api **已在同一 Docker 网络** (`n8n_default`) 中！

这意味着：
- ✅ n8n 可以直接通过容器名访问：`http://xhs-api:3000`
- ✅ 也可以使用服务器 IP：`http://101.43.149.208:3000`
- ✅ 网络通信正常，不需要额外配置

**推荐使用方式**:
```
http://xhs-api:3000/api/xxx
```

**备用方式**（如果容器名不工作）:
```
http://101.43.149.208:3000/api/xxx
```

## 安全建议

> [!WARNING]
> 当前配置中的敏感信息已暴露，建议采取以下措施：

1. **修改密码**: 考虑使用更复杂的密码
2. **配置防火墙**: 限制 5678 和 3000 端口的访问 IP
3. **启用 HTTPS**: 使用 Nginx 反向代理 + SSL 证书
4. **API 鉴权**: 为小红书 API 添加访问令牌验证

## 数据持久化

- **n8n 数据目录**: `./n8n_data`
- **包含内容**:
  - 工作流定义
  - 执行历史
  - 凭证信息（加密存储）
  - 配置文件

> [!IMPORTANT]
> 定期备份 `n8n_data` 目录，避免数据丢失！

## 维护命令

### 查看日志
```bash
docker-compose logs -f n8n
docker logs -f xhs-api
```

### 重启服务
```bash
docker-compose restart n8n
docker restart xhs-api
```

### 更新 n8n
```bash
docker-compose pull n8n
docker-compose up -d n8n
```

## 后续优化建议

1. **合并 compose 文件**: 统一管理所有服务
2. **添加环境变量文件**: 使用 `.env` 管理敏感配置
3. **配置反向代理**: 使用 Nginx 提供 HTTPS 访问
4. **设置监控**: 使用 Uptime Kuma 或类似工具监控服务状态
