# slash Prompts

> 项目：yourselfhosted/slash
> 技术栈：React + Vite + TypeScript 前端，Go + SQLite 后端，gRPC-Web，i18next 国际化

---

## 功能迭代

**1. 添加链接分组/文件夹功能**
在 slash 中为短链接添加分组管理功能。用户可以创建文件夹，将相关链接归入同一文件夹，在侧边栏以树形结构展示，支持拖拽移动链接到不同文件夹，提升大量链接的管理效率。

**2. 支持链接访问统计**
在 slash 中为每个短链接添加访问统计功能，记录总点击次数、每日点击趋势、访问来源（Referer）、访问者地区（基于 IP GeoIP）。在链接详情页显示统计图表。

**3. 添加链接过期时间设置**
在 slash 中为短链接添加过期时间功能。用户可以设置链接的有效期（如 7 天、30 天或自定义日期），过期后链接自动失效并返回 410 Gone，在链接列表中显示过期状态标识。

**4. 支持批量导入链接**
在 slash 中添加批量导入功能，支持从 CSV 文件（包含 shortcode、URL、描述字段）批量创建短链接。提供导入模板下载，导入时验证 shortcode 唯一性，显示导入结果摘要。

**5. 添加链接二维码生成**
在 slash 的链接详情页添加二维码生成功能，为每个短链接自动生成对应的二维码图片，支持下载为 PNG 格式，方便在线下场景（海报、名片）使用。

---

## Bug 修复

**6. 修复 shortcode 包含特殊字符时跳转失败**
在 slash 中，当 shortcode 包含连字符（-）或下划线（_）以外的特殊字符时，访问短链接会返回 404。请在 shortcode 验证逻辑中明确允许的字符集，并在前端输入时实时提示不合法字符。

**7. 修复链接列表在大量数据时加载缓慢**
在 slash 中，当用户创建超过 500 个短链接时，链接列表页面加载明显变慢。请为链接列表 API 添加分页支持，前端实现虚拟滚动或分页加载，避免一次性加载所有数据。

**8. 修复多用户环境下 shortcode 冲突**
在 slash 的多用户模式下，不同用户可能创建相同的 shortcode，导致访问时跳转到错误的链接。请在 shortcode 唯一性检查中区分用户维度，或改为全局唯一性约束并提示用户。

**9. 修复链接预览在 OpenGraph 抓取失败时崩溃**
在 slash 中，当为链接抓取 OpenGraph 预览信息时，如果目标网站返回错误或超时，前端会显示空白卡片甚至崩溃。请添加错误边界处理，抓取失败时显示默认占位图和链接 URL。

**10. 修复暗色模式下部分组件颜色不正确**
在 slash 的暗色模式下，部分 UI 组件（如下拉菜单、模态框背景）仍使用浅色主题颜色，导致视觉不一致。请检查这些组件的 Tailwind CSS 类名，确保正确使用 `dark:` 前缀变体。

---

## 重构

**11. 将 gRPC-Web 调用封装为 React Query Hooks**
slash 前端直接在组件中调用 gRPC-Web 客户端，缺乏统一的缓存和错误处理。请将所有 gRPC-Web 调用封装为 TanStack Query 的 `useQuery`/`useMutation` Hooks，统一管理请求状态和缓存失效。

**12. 将后端路由按功能模块拆分**
slash 的 Go 后端路由集中在少数文件中。请按功能模块拆分：`handler/shortcut.go`、`handler/user.go`、`handler/collection.go`，每个模块独立注册路由，提升代码可维护性。

---

## 测试

**13. 为短链接跳转逻辑编写单元测试**
使用 Go 的 testing 包为 slash 的短链接跳转处理函数编写单元测试，覆盖：正常跳转、shortcode 不存在（404）、链接已过期（410）、访问次数统计更新。

**14. 为前端链接管理页面编写 E2E 测试**
使用 Playwright 为 slash 编写端到端测试，覆盖：登录、创建短链接、访问短链接验证跳转、编辑链接、删除链接。使用测试数据库隔离测试环境。

**15. 为 shortcode 验证函数编写单元测试**
为 slash 的 shortcode 验证工具函数编写完整单元测试，覆盖：合法 shortcode（字母数字连字符）、非法字符、长度限制（最小/最大）、保留关键字（api/admin 等）。

---

## 代码理解

**16. 解释 slash 的 gRPC-Web 通信架构**
在 slash 中，前端通过 gRPC-Web 与 Go 后端通信。请解释 proto 文件的定义方式、如何生成 TypeScript 客户端代码、gRPC-Web 与 REST API 相比的优势，以及如何在浏览器中调试 gRPC-Web 请求。

**17. 解释 slash 的多用户权限模型**
在 slash 中，不同用户的链接是如何隔离的？管理员和普通用户的权限差异是什么？访问控制是在哪一层实现的（路由中间件？gRPC 拦截器？）？如何添加新的权限角色？

---

## DevOps

**18. 编写 GitHub Actions 多架构构建流水线**
为 slash 编写 `.github/workflows/docker-build.yml`，实现推送 main 分支时自动构建多架构（amd64/arm64）Docker 镜像并推送到 Docker Hub，分别缓存 pnpm 依赖和 Go 模块缓存。

**19. 编写 docker-compose.yml 生产部署配置**
为 slash 编写 `docker-compose.yml`，包含：slash 服务（映射 5231 端口）、数据目录挂载（`./data:/var/opt/slash`）、环境变量配置（端口、模式）、健康检查、自动重启策略。

**20. 编写数据库备份脚本**
为 slash 编写自动备份脚本，定期备份 SQLite 数据库文件（`/var/opt/slash/slash.db`），保留最近 7 天的备份，支持通过环境变量配置备份目录，并在备份完成后输出文件大小和时间戳。

---

## 构建与截图命令

**构建截图：**
```bash
cd /path/to/slash && docker build -t slash-test .
```

**网页截图：**
```bash
docker run -d -p 5231:5231 --name slash-test slash-test && sleep 3 && open http://localhost:5231
```

**清理：**
```bash
docker rm -f slash-test && docker rmi slash-test
```
