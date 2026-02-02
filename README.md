# 我的 n8n 自动化项目

这是一个基于 Docker 的 n8n 工作流自动化项目，用于构建各种自动化流程。

## 📁 项目结构

```
my-n8n-project/
├── docker-compose.yml   # Docker Compose 配置文件（核心）
├── .env                 # 环境变量配置（密码、API Keys）
├── workflows/           # n8n 工作流 JSON 文件（版本控制）
├── local_files/         # 本地文件中转站
│   ├── inputs/          # 输入文件（照片、录音等）
│   ├── outputs/         # 输出文件（生成的图片、文案）
│   └── knowledge/       # 知识库（Markdown 资料）
├── scripts/             # JavaScript 脚本（复杂逻辑先在这里测试）
└── n8n_data/            # n8n 数据持久化（自动生成，不要手动修改）
```

## 🚀 快速开始

### 1. 前置要求

确保已安装：
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)

### 2. 配置环境变量

编辑 `.env` 文件，设置你的用户名和密码：

```env
N8N_USER=admin
N8N_PASSWORD=你的强密码
```

### 3. 启动 n8n

在项目根目录打开终端，运行：

```bash
docker-compose up -d
```

### 4. 访问 n8n

打开浏览器访问：[http://localhost:5678](http://localhost:5678)

使用 `.env` 文件中设置的用户名和密码登录。

## 📖 使用指南

### 停止 n8n

```bash
docker-compose down
```

### 查看日志

```bash
docker-compose logs -f
```

### 重启 n8n

```bash
docker-compose restart
```

### 更新 n8n 到最新版本

```bash
docker-compose pull
docker-compose up -d
```

## 💡 常见使用场景

### 1. 处理本地文件

在 n8n 工作流中使用 "Read/Write Files from Disk" 节点：
- 读取输入文件: `/local_files/inputs/your-file.jpg`
- 保存输出文件: `/local_files/outputs/result.jpg`

### 2. 使用知识库

将参考资料放在 `local_files/knowledge/` 目录：
- 在工作流中读取: `/local_files/knowledge/brand-guidelines.md`
- 配合 AI 节点实现 RAG（检索增强生成）

### 3. 备份工作流

定期从 n8n 界面导出工作流 JSON 文件，保存到 `workflows/` 目录进行版本控制。

## 🔧 开发建议

1. **复杂代码先本地测试**: 在 `scripts/` 目录编写和测试 JavaScript 代码，再复制到 n8n Code 节点
2. **版本控制**: 使用 Git 管理 `workflows/`、`scripts/` 和 `local_files/knowledge/`
3. **环境变量安全**: 不要将 `.env` 文件提交到 Git，添加到 `.gitignore`

## 🛡️ 安全提示

- ⚠️ 不要在代码中硬编码 API Keys，使用 `.env` 文件
- ⚠️ 定期更改 n8n 登录密码
- ⚠️ 如果需要公网访问，务必使用 HTTPS 和强密码

## 📚 资源链接

- [n8n 官方文档](https://docs.n8n.io/)
- [n8n 工作流模板](https://n8n.io/workflows/)
- [n8n 社区论坛](https://community.n8n.io/)

## ❓ 常见问题

### Q: 启动失败怎么办？

检查 Docker Desktop 是否正在运行，端口 5678 是否被占用。

### Q: 如何访问容器内部？

```bash
docker exec -it n8n /bin/sh
```

### Q: 数据会丢失吗？

不会，所有数据都持久化在 `n8n_data/` 目录中，除非你手动删除。

---

**开始构建你的自动化工作流吧！** 🎉
