# Slash

自托管链接管理与短链接平台，中文界面。

## 功能特性

- 创建和管理短链接
- 链接分组管理
- 访问统计
- 多用户支持
- 默认中文界面

## 快速部署

```bash
docker run -d -p 5231:5231 -v $(pwd)/data:/var/opt/slash --name slash wsng911/slash:latest
```

访问 `http://localhost:5231`
