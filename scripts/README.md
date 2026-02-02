# 脚本目录

这个目录用于存放复杂的 JavaScript/TypeScript 代码，在 n8n 中使用之前可以先在这里测试。

## 为什么需要这个目录？

n8n 的 "Code" 节点虽然强大，但直接在里面写复杂逻辑比较困难：
- ❌ 没有代码提示和自动补全
- ❌ 难以调试
- ❌ 无法版本控制

所以推荐的工作流程是：
1. 在这个目录中编写和测试代码
2. 测试通过后，复制到 n8n 的 Code 节点

## 适合存放的脚本

- 🔧 **数据处理函数**: 复杂的数据转换、清洗逻辑
- 🎨 **格式化工具**: JSON/XML 转换、文本处理
- 🔌 **API 调用封装**: 复杂的第三方 API 调用
- 🧮 **业务逻辑**: 特定的计算或判断逻辑

## 示例文件结构

```
scripts/
├── utils/
│   ├── text-formatter.js       # 文本格式化工具
│   └── image-processor.js      # 图片处理辅助函数
├── api/
│   ├── xiaohongshu-api.js     # 小红书 API 封装
│   └── openai-helper.js       # OpenAI 调用辅助
└── tests/
    └── test-utils.js           # 测试脚本
```

## 如何使用

### 1. 本地开发和测试

```bash
# 安装 Node.js (如果还没有)
# 在项目根目录初始化 npm (可选)
npm init -y

# 安装需要的依赖
npm install axios cheerio

# 运行测试
node scripts/your-script.js
```

### 2. 在 n8n 中使用

在 n8n 的 "Code" 节点中：
- 复制你测试好的函数
- 注意 n8n 的 Code 节点有特定的输入输出格式
- 示例：

```javascript
// 在 scripts/ 中开发的函数
function processText(text) {
  // 你的复杂逻辑
  return result;
}

// 在 n8n Code 节点中使用
const inputText = $input.all()[0].json.text;
const result = processText(inputText);

return [{ json: { result } }];
```

## 注意事项

- n8n 的 Code 节点运行环境可能与本地不同
- 某些 npm 包在 n8n 中可能不可用
- 优先使用 n8n 内置的库和函数
