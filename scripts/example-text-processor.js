/**
 * 示例脚本：文本处理工具
 * 
 * 这个文件展示如何在本地编写和测试代码，然后在 n8n 中使用
 */

// ============================================
// 1. 文本清洗和格式化
// ============================================

/**
 * 清理文本中的多余空格和换行
 */
function cleanText(text) {
  return text
    .replace(/\s+/g, ' ')           // 多个空格替换为单个空格
    .replace(/\n\s*\n/g, '\n\n')   // 多个空行替换为双换行
    .trim();                        // 去除首尾空格
}

/**
 * 将文本转换为标题格式（首字母大写）
 */
function toTitleCase(text) {
  return text.replace(/\b\w/g, (char) => char.toUpperCase());
}

/**
 * 统计文本字数（中英文混合）
 */
function countWords(text) {
  const chineseCount = (text.match(/[\u4e00-\u9fa5]/g) || []).length;
  const englishCount = (text.match(/[a-zA-Z]+/g) || []).length;
  
  return {
    chinese: chineseCount,
    english: englishCount,
    total: chineseCount + englishCount
  };
}

// ============================================
// 2. 数据提取
// ============================================

/**
 * 从文本中提取所有邮箱地址
 */
function extractEmails(text) {
  const emailRegex = /[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g;
  return text.match(emailRegex) || [];
}

/**
 * 从文本中提取所有 URL
 */
function extractUrls(text) {
  const urlRegex = /https?:\/\/[^\s]+/g;
  return text.match(urlRegex) || [];
}

/**
 * 从文本中提取标签（#hashtag 格式）
 */
function extractHashtags(text) {
  const hashtagRegex = /#[\w\u4e00-\u9fa5]+/g;
  return text.match(hashtagRegex) || [];
}

// ============================================
// 3. 本地测试
// ============================================

// 只在直接运行此脚本时执行测试（不在 n8n 中执行）
if (typeof require !== 'undefined' && require.main === module) {
  console.log('=== 文本处理工具测试 ===\n');
  
  const testText = `
    这是一个    测试文本。  
    
    
    包含多个空格和空行。
    
    联系方式：test@example.com, hello@world.com
    网站：https://example.com
    标签：#n8n #自动化 #测试
  `;
  
  console.log('原始文本：', testText);
  console.log('\n清理后：', cleanText(testText));
  console.log('\n字数统计：', countWords(testText));
  console.log('\n提取的邮箱：', extractEmails(testText));
  console.log('\n提取的URL：', extractUrls(testText));
  console.log('\n提取的标签：', extractHashtags(testText));
}

// ============================================
// 4. 导出函数（供 n8n 使用）
// ============================================

// 在 n8n 的 Code 节点中，可以将上面的函数复制过去使用：
/*

// n8n Code 节点示例：

// 获取输入数据
const inputText = $input.all()[0].json.text;

// 处理文本（复制上面的函数到这里）
const cleaned = cleanText(inputText);
const stats = countWords(cleaned);
const emails = extractEmails(cleaned);
const urls = extractUrls(cleaned);
const hashtags = extractHashtags(cleaned);

// 返回结果
return [{
  json: {
    original: inputText,
    cleaned: cleaned,
    stats: stats,
    emails: emails,
    urls: urls,
    hashtags: hashtags
  }
}];

*/

// Node.js 导出（供其他脚本导入）
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    cleanText,
    toTitleCase,
    countWords,
    extractEmails,
    extractUrls,
    extractHashtags
  };
}
