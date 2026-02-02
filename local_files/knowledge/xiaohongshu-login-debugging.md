# 小红书浏览器自动化登录问题调试指南 🔍

## 问题现状

**错误信息**：
```
waiting for locator('.login-container') to be visible
Timeout: 60000ms exceeded
```

**API 端点**：`POST /api/auth/login`

**容器信息**：
- 镜像：`donney521/xhs-tools-amd64`
- 容器名：`xhs-api`
- 端口：3000

---

## 调查步骤

### 第 1 步: 查看容器日志

#### 命令（通过 iflow 在服务器执行）

```bash
# 查看最近 100 行日志
docker logs xhs-api --tail 100

# 查看实时日志
docker logs xhs-api -f

# 查看包含错误的日志
docker logs xhs-api 2>&1 | grep -i error

# 查看登录相关日志
docker logs xhs-api 2>&1 | grep -i login
```

#### 需要关注的信息

- [ ] Playwright 浏览器是否成功启动
- [ ] 登录页面的实际 URL
- [ ] 是否有错误堆栈信息
- [ ] 超时时使用的选择器
- [ ] 是否有网络请求失败

**记录日志输出**：
```
（粘贴实际日志内容到这里）
```

---

### 第 2 步: 检查 Playwright 浏览器状态

#### 进入容器检查

```bash
# 进入容器
docker exec -it xhs-api /bin/sh

# 查看 Playwright 安装路径
find / -name "playwright" 2>/dev/null

# 查看浏览器安装情况
ls -la ~/.cache/ms-playwright/ 2>/dev/null || \
ls -la /root/.cache/ms-playwright/ 2>/dev/null

# 检查 Chromium 是否存在
which chromium
which chromium-browser

# 查看环境变量
env | grep -i playwright
env | grep -i browser
```

**记录结果**：
```
（粘贴检查结果）
```

---

### 第 3 步: 分析小红书登录页面 DOM 结构

#### 手动访问登录页面

1. **打开小红书创作者平台登录页**：
   - URL: https://creator.xiaohongshu.com/
   - 或: https://creator.xiaohongshu.com/login

2. **打开开发者工具** (F12)

3. **切换到 Elements / 元素 标签**

4. **搜索 `.login-container`**：
   - 按 Ctrl+F (Windows) 或 Cmd+F (Mac)
   - 搜索 `login-container`

5. **查找实际的登录表单元素**：
   ```
   可能的选择器：
   - .login-container
   - .login-form
   - .login-panel
   - #login
   - [class*="login"]
   ```

#### 记录实际 DOM 结构

```html
<!-- 粘贴实际的登录容器 HTML 结构 -->
<!-- 示例： -->
<div class="实际的类名">
  <form class="实际的表单类名">
    <input name="username" />
    <input name="password" type="password" />
    <button type="submit">登录</button>
  </form>
</div>
```

**实际选择器**：
- 登录容器：`________________`
- 用户名输入框：`________________`
- 密码输入框：`________________`
- 登录按钮：`________________`

---

### 第 4 步: 查找 xhs-api 源代码

#### 搜索 GitHub 仓库

**可能的仓库地址**：
1. https://github.com/donney521/xhs-tools
2. https://github.com/donney521/xhs-tools-amd64
3. 搜索: "xhs-tools" + "donney521"

#### 查看登录实现代码

**需要找到的文件**：
- `login.js` / `auth.js` / `playwright-login.js`
- 配置文件（可能包含选择器定义）

**记录发现**：
```javascript
// 粘贴实际的登录代码片段
```

#### 检查是否有配置选项

查找环境变量或配置文件：
- [ ] 是否可以自定义选择器？
- [ ] 是否可以调整超时时间？
- [ ] 是否有调试模式？
- [ ] 是否有更新/新版本？

---

### 第 5 步: Docker Hub 镜像信息

访问：https://hub.docker.com/r/donney521/xhs-tools-amd64

**需要确认**：
- [ ] 最新版本号
- [ ] 更新日期
- [ ] 是否有使用文档
- [ ] 是否有环境变量说明

**记录信息**：
```
当前版本：
最新版本：
更新说明：
```

---

## 可能的原因分析

### 原因 1: 页面结构变化 ✅ 最可能

**现象**：小红书更新了登录页面，`.login-container` 选择器不再有效

**验证方法**：
- 查看第 3 步的 DOM 结构
- 对比代码中的选择器

**解决方案**：
- 更新选择器（如果可以配置）
- 等待 xhs-api 镜像更新
- 或使用 Cookie 认证方案

---

### 原因 2: 浏览器未正确安装

**现象**：Playwright Chromium 缺失或损坏

**验证方法**：
- 查看第 2 步的检查结果

**解决方案**：
```bash
# 重新安装浏览器
docker exec -it xhs-api npx playwright install chromium

# 或重建容器
docker-compose down xhs-api
docker-compose up -d xhs-api
```

---

### 原因 3: 网络问题

**现象**：无法访问小红书登录页面

**验证方法**：
```bash
# 在容器内测试网络
docker exec -it xhs-api curl -I https://creator.xiaohongshu.com/
```

**解决方案**：
- 检查服务器网络
- 配置代理（如需要）

---

### 原因 4: 反爬虫/验证码

**现象**：小红书检测到自动化行为，显示验证码

**验证方法**：
- 查看日志是否有 "captcha" 或 "verification"
- 手动访问时是否触发验证码

**解决方案**：
- 降低请求频率
- 使用 Cookie 认证（推荐）
- 考虑使用 Proxy/User-Agent 轮换

---

## 修复建议

### 短期方案（推荐）✅

**使用 Cookie 认证绕过登录**

参见：[小红书 Cookie 认证指南](./xiaohongshu-cookie-auth-guide.md)

---

### 长期方案（如果需要自动化登录）

#### 方案 A: 等待官方更新

监控 xhs-api 镜像更新：
```bash
# 拉取最新镜像
docker pull donney521/xhs-tools-amd64:latest

# 重建容器
docker-compose up -d --force-recreate xhs-api
```

#### 方案 B: Fork 并修改代码

如果找到源代码：
1. Fork 仓库
2. 更新选择器
3. 构建自己的镜像
4. 使用自定义镜像

#### 方案 C: 使用替代工具

搜索其他小红书 API 工具：
- `xiaohongshu-api`
- `red-book-api`
- 官方 API（如果有）

---

## 调试清单

完成以下检查，确定问题根源：

### 容器和服务
- [ ] xhs-api 容器正在运行
- [ ] 容器日志无致命错误
- [ ] 端口 3000 正常监听

### 浏览器环境
- [ ] Playwright 已安装
- [ ] Chromium 浏览器存在
- [ ] 浏览器可以正常启动

### 网络连接
- [ ] 容器可以访问外网
- [ ] 可以访问 creator.xiaohongshu.com
- [ ] DNS 解析正常

### 登录页面
- [ ] 确认登录页面 URL
- [ ] 确认实际 DOM 结构
- [ ] 确认元素选择器
- [ ] 检查是否有验证码

### 源代码和文档
- [ ] 找到 GitHub 仓库（如果有）
- [ ] 查看 Docker Hub 描述
- [ ] 确认最新版本
- [ ] 查找配置选项

---

## 下一步行动

### 如果找到问题原因

1. **页面结构变化** → 联系 xhs-api 作者报告问题
2. **浏览器问题** → 重新安装浏览器
3. **网络问题** → 检查服务器网络配置
4. **验证码** → 使用 Cookie 方案

### 如果无法解决

**推荐使用 Cookie 认证方案**：
- 稳定可靠
- 立即可用
- 不依赖浏览器自动化

参见：[Cookie 认证指南](./xiaohongshu-cookie-auth-guide.md)

---

## 调试日志记录模板

### 调试信息记录

**日期**：2026-01-30

**容器日志**：
```
（粘贴关键日志）
```

**浏览器检查**：
```
（粘贴检查结果）
```

**DOM 结构**：
```html
（粘贴实际 HTML）
```

**源代码发现**：
```
仓库地址：
相关代码：
配置选项：
```

**问题诊断**：
- 根本原因：________________
- 影响范围：________________
- 修复建议：________________

---

## 联系和反馈

如果成功解决问题或有新发现，请更新此文档！

**已知问题列表**：
1. `.login-container` 选择器在 2026-01-30 失效 ❌
2. （待补充）

**成功案例**：
1. （待补充）
