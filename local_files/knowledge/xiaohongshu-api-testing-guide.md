# 小红书 API 测试与诊断指南

## 第一步：检查服务运行状态

### 1. 登录到你的腾讯云服务器

```bash
# 使用 SSH 连接
ssh root@101.43.149.208
```

### 2. 检查容器是否运行

```bash
# 查看所有运行中的容器
docker ps

# 专门查找 xhs-api 容器
docker ps | grep xhs-api

# 如果没有看到，查看所有容器（包括停止的）
docker ps -a | grep xhs-api
```

**预期输出**:
```
CONTAINER ID   IMAGE                        STATUS         PORTS                    NAMES
xxxxx          donney521/xhs-tools-amd64   Up 2 hours     0.0.0.0:3000->3000/tcp   xhs-api
```

> [!IMPORTANT]
> 如果 STATUS 显示 `Exited` 或者根本没有这个容器，说明服务没有启动

### 3. 如果容器没有运行，启动它

```bash
# 进入包含 docker-compose.yml 的目录
cd /path/to/your/compose/directory

# 启动 xhs-api 容器
docker-compose up -d xhs-api

# 查看启动日志
docker logs xhs-api
```

---

## 第二步：测试 API 可访问性

### 方法 1️⃣: 从服务器内部测试

```bash
# 测试容器内部服务是否启动
curl http://localhost:3000

# 或者测试健康检查端点（如果有）
curl http://localhost:3000/health
curl http://localhost:3000/api/health
curl http://localhost:3000/

# 查看完整响应头
curl -i http://localhost:3000/
```

**可能的输出**:

✅ **成功**:
```json
{"status": "ok", "message": "xhs-tools API is running"}
```

或者显示 API 文档/欢迎页面的 HTML

❌ **失败**:
```
curl: (7) Failed to connect to localhost port 3000: Connection refused
```
→ 说明容器内的服务没有启动

### 方法 2️⃣: 从外网测试

在**你的本地电脑**（不是服务器）打开浏览器或命令行：

```bash
# Windows PowerShell
curl http://101.43.149.208:3000

# 或者直接在浏览器访问
# http://101.43.149.208:3000
```

❌ **如果超时或拒绝连接**:
→ 说明防火墙没有开放 3000 端口

---

## 第三步：解决网络问题

### 问题 A: 端口未开放

你需要在**腾讯云防火墙**中开放 3000 端口：

1. 登录腾讯云控制台
2. 进入轻量应用服务器管理页面
3. 选择你的服务器实例
4. 点击"防火墙"选项卡
5. 添加规则：
   - **协议**: TCP
   - **端口**: 3000
   - **策略**: 允许
   - **来源**: 0.0.0.0/0 (或限制为你的 IP)

### 问题 B: n8n 无法访问 xhs-api（Docker 网络隔离）

由于 n8n 和 xhs-api 在不同的 compose 文件中，需要解决网络连接问题。

#### 🔧 **解决方案 1: 使用服务器 IP（推荐，最简单）**

在 n8n 的 HTTP Request 节点中使用：
```
http://101.43.149.208:3000/api/endpoint
```

而不是：
```
http://xhs-api:3000/api/endpoint
```

#### 🔧 **解决方案 2: 合并 compose 文件（推荐，最优）**

将两个服务合并到同一个 `compose.yaml` 文件中：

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
    depends_on:
      - xhs-api

  xhs-api:
    image: donney521/xhs-tools-amd64
    container_name: xhs-api
    restart: always
    ports:
      - "3000:3000"
```

这样 n8n 就可以通过 `http://xhs-api:3000` 访问了。

#### 🔧 **解决方案 3: 创建共享网络**

保持两个 compose 文件，但创建共享网络：

```bash
# 创建共享网络
docker network create n8n-network

# 修改 n8n 的 compose.yaml，添加：
networks:
  default:
    name: n8n-network
    external: true

# 修改 xhs-api 的 docker-compose.yml，添加：
networks:
  default:
    name: n8n-network
    external: true

# 重启两个服务
docker-compose restart
```

---

## 第四步：获取 API 文档

### 查看 xhs-api 的实际 API 端点

```bash
# 查看容器日志，可能包含 API 文档链接
docker logs xhs-api

# 进入容器查看
docker exec -it xhs-api /bin/sh

# 如果容器有文档目录，查看
ls /app
cat /app/README.md
```

### 常见的 API 文档访问方式

尝试访问这些 URL（浏览器或 curl）：

```bash
# Swagger UI 文档
curl http://101.43.149.208:3000/docs
curl http://101.43.149.208:3000/swagger
curl http://101.43.149.208:3000/api-docs

# OpenAPI JSON
curl http://101.43.149.208:3000/openapi.json
curl http://101.43.149.208:3000/api/v1

# 根路径通常会显示可用端点
curl http://101.43.149.208:3000/
```

### 查看 Docker Hub 或 GitHub

由于镜像是 `donney521/xhs-tools-amd64`，可以查找：

1. **Docker Hub**: https://hub.docker.com/r/donney521/xhs-tools-amd64
2. **GitHub**: 搜索 "donney521 xhs-tools" 或 "xhs-tools-amd64"

---

## 第五步：在 n8n 中测试连接

### 创建简单的测试工作流

1. 登录你的 n8n: http://101.43.149.208:5678
2. 创建新工作流
3. 添加 **Manual Trigger** 节点
4. 添加 **HTTP Request** 节点

**HTTP Request 配置**:
```json
{
  "method": "GET",
  "url": "http://101.43.149.208:3000/",
  "options": {
    "timeout": 10000
  }
}
```

5. 点击 **Execute Node** 测试

### 查看响应

✅ **成功示例**:
```json
{
  "statusCode": 200,
  "body": {
    "status": "ok",
    "endpoints": [...]
  }
}
```

❌ **失败示例**:
```
Error: connect ECONNREFUSED 101.43.149.208:3000
```

---

## 第六步：常见错误诊断

### 错误 1: `ECONNREFUSED`

**原因**: 连接被拒绝
- xhs-api 容器未运行
- 端口未开放
- 防火墙阻止

**解决**: 回到第一步和第三步检查

### 错误 2: `ETIMEDOUT`

**原因**: 连接超时
- 防火墙规则未生效
- 服务器网络问题
- 端口配置错误

**解决**: 检查防火墙规则，等待几分钟后重试

### 错误 3: `404 Not Found`

**原因**: API 端点不存在
- URL 路径错误
- API 版本不对

**解决**: 查看 API 文档，确认正确的端点

### 错误 4: `401 Unauthorized` 或 `403 Forbidden`

**原因**: 需要认证
- API 需要 token 或 cookie
- 需要登录小红书账号

**解决**: 查看 xhs-api 文档，了解认证方式

---

## 第七步：实际测试流程示例

### 完整的命令测试流程

```bash
# 1. 连接服务器
ssh root@101.43.149.208

# 2. 检查容器
docker ps | grep xhs-api

# 3. 查看日志
docker logs xhs-api --tail 50

# 4. 测试连接
curl -v http://localhost:3000/

# 5. 如果成功，测试具体端点（根据实际文档调整）
curl -X GET http://localhost:3000/api/status
curl -X POST http://localhost:3000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username": "test", "password": "test"}'

# 6. 检查返回的响应和错误信息
```

---

## 下一步建议

1. **先完成上述所有检查步骤**
2. **将测试结果告诉我**，包括：
   - 容器运行状态
   - curl 命令的输出
   - API 返回的具体内容
   - 任何错误信息
3. **我会根据实际情况帮你调整配置**

---

## 快速诊断清单

- [ ] xhs-api 容器正在运行 (`docker ps`)
- [ ] 从服务器内部可以访问 localhost:3000
- [ ] 从外网可以访问 101.43.149.208:3000
- [ ] 腾讯云防火墙已开放 3000 端口
- [ ] 知道 xhs-api 的实际 API 文档地址
- [ ] 在 n8n 中成功连接到 API
- [ ] 了解 API 的认证方式（如果需要）

完成这些检查后，你就能确定具体问题所在了！
