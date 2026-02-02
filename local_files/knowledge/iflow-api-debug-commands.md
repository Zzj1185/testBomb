请使用 iflow 在腾讯云服务器上执行以下命令，帮助我们排查 API 参数问题：

## 方法 1: 快速测试（推荐）

```bash
# 查看容器日志（查找错误详情）
docker logs xhs-api --tail 50

# 测试基本请求
curl -X POST http://localhost:3000/api/note/publish \
  -H "Content-Type: application/json" \
  -H "Cookie: abRequestId=e09c41c5-035c-5336-a4d9-9614cb6cf2cc; xsecappid=xhs-pc-web; a1=19b3190f7fdgrk1y1cogfoua4xvwo440u14gw4vz750000380620; webId=a0dec725981ed96115c26cd361a2aec5; gid=yjDqyjyyyK70yjDqyj8iWy4hifkFTyvySlki4uWl704Chk28El448E888qY8KJ88df0JyJWK; webBuild=5.8.0; acw_tc=0ad583db17697352868503093ed4cce7273081ccb89c9ee481e51dc60aad63; websectiga=7750c37de43b7be9de8ed9ff8ea0e576519e8cd2157322eb972ecb429a7735d4; sec_poison_id=ec3ebc90-0a1f-414c-9e84-24588515c3f3; loadts=1769736190822; unread={%22ub%22:%2264145652000000000703b269%22%2C%22ue%22:%2263e4d5ce0000000008023989%22%2C%22uc%22:19}; web_session=040069b82155fc9b04e15740493b4b7536025f; id_token=VjEAALoA+yV1ijzXPsBYq+RR7nca4dOqh8PjMkQdOPam47rbWqMA/OT5UHheg7v7vWOa/ob4vkK6WmhJA4JqcUZCiV1xBYKQuLczCt47EC4/fHjD5oENQkEcU61F7kf8PvjcFM97" \
  -d '{"title":"测试","content":"测试内容","tags":["测试"]}'
```

## 方法 2: 查看 API 文档

```bash
# 尝试访问 API 文档
curl http://localhost:3000/docs
curl http://localhost:3000/api-docs
curl http://localhost:3000/swagger

# 查看根路径
curl http://localhost:3000/
```

## 方法 3: 进入容器查看

```bash
# 进入容器
docker exec -it xhs-api /bin/sh

# 查找 API 相关文件
find / -name "*.js" -o -name "*.ts" | grep -i publish

# 退出容器
exit
```

---

## 常见必填参数可能性

根据错误 "Required, Required"，可能缺少的字段：

1. **images** - 图片数组（可能必填，即使为空）
2. **type** 或 **note_type** - 笔记类型
3. **desc** - 描述（可能 content 字段名不对）
4. **cover** - 封面图
5. **publish_time** - 发布时间

让我们先看日志和测试结果！
