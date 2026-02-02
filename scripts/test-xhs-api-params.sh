#!/bin/bash
# 小红书 API 参数排查脚本

echo "======================================"
echo "小红书 API 参数测试"
echo "======================================"
echo ""

# 保存 Cookie 到变量（避免命令行太长）
COOKIE="abRequestId=e09c41c5-035c-5336-a4d9-9614cb6cf2cc; xsecappid=xhs-pc-web; a1=19b3190f7fdgrk1y1cogfoua4xvwo440u14gw4vz750000380620; webId=a0dec725981ed96115c26cd361a2aec5; gid=yjDqyjyyyK70yjDqyj8iWy4hifkFTyvySlki4uWl704Chk28El448E888qY8KJ88df0JyJWK; webBuild=5.8.0; acw_tc=0ad583db17697352868503093ed4cce7273081ccb89c9ee481e51dc60aad63; websectiga=7750c37de43b7be9de8ed9ff8ea0e576519e8cd2157322eb972ecb429a7735d4; sec_poison_id=ec3ebc90-0a1f-414c-9e84-24588515c3f3; loadts=1769736190822; unread={%22ub%22:%2264145652000000000703b269%22%2C%22ue%22:%2263e4d5ce0000000008023989%22%2C%22uc%22:19}; web_session=040069b82155fc9b04e15740493b4b7536025f; id_token=VjEAALoA+yV1ijzXPsBYq+RR7nca4dOqh8PjMkQdOPam47rbWqMA/OT5UHheg7v7vWOa/ob4vkK6WmhJA4JqcUZCiV1xBYKQuLczCt47EC4/fHjD5oENQkEcU61F7kf8PvjcFM97"

echo "1. 测试健康检查端点"
echo "-----------------------------------"
curl -s http://localhost:3000/api/health | jq '.' 2>/dev/null || curl -s http://localhost:3000/api/health
echo ""
echo ""

echo "2. 测试当前参数格式（会失败，看错误详情）"
echo "-----------------------------------"
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "platform": "rednote",
    "title": "测试标题",
    "content": "测试内容",
    "tags": ["测试"]
  }' 2>&1 | jq '.' 2>/dev/null || curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "platform": "rednote",
    "title": "测试标题",
    "content": "测试内容",
    "tags": ["测试"]
  }'
echo ""
echo ""

echo "3. 尝试不同的参数组合"
echo "-----------------------------------"

echo "3.1 尝试添加 type 字段："
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "type": "note",
    "title": "测试标题",
    "content": "测试内容",
    "tags": ["测试"]
  }' 2>&1 | jq '.' 2>/dev/null || echo "请求执行"
echo ""

echo "3.2 尝试 desc 字段替代 content："
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "title": "测试标题",
    "desc": "测试内容",
    "tags": ["测试"]
  }' 2>&1 | jq '.' 2>/dev/null || echo "请求执行"
echo ""

echo "3.3 尝试 note_type 字段："
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "note_type": "normal",
    "title": "测试标题",
    "content": "测试内容",
    "tags": ["测试"]
  }' 2>&1 | jq '.' 2>/dev/null || echo "请求执行"
echo ""

echo "3.4 尝试添加 images 空数组："
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: $COOKIE" \
  -d '{
    "title": "测试标题",
    "content": "测试内容",
    "tags": ["测试"],
    "images": []
  }' 2>&1 | jq '.' 2>/dev/null || echo "请求执行"
echo ""

echo ""
echo "======================================"
echo "查看容器日志（最近 20 行）"
echo "======================================"
docker logs xhs-api --tail 20

echo ""
echo "======================================"
echo "检查 API 文档端点"
echo "======================================"
echo "尝试访问 /docs 或 /api-docs："
curl -s http://localhost:3000/docs | head -20
echo ""
curl -s http://localhost:3000/api-docs | head -20
echo ""
curl -s http://localhost:3000/swagger | head -20
