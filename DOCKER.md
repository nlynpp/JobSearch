# Docker 部署

本配置面向本机或可信内网使用。JobLab 当前没有生产级身份认证、权限隔离和 API 限流，请勿直接暴露到公网。

## 启动

1. 如需 AI 分析，从示例文件创建 `.env`，并填写自己的密钥：

   ```powershell
   Copy-Item .env.example .env
   ```

   不配置密钥也可以启动，分析功能会使用项目已有的规则降级路径。

2. 构建并启动：

   ```powershell
   docker compose up -d --build
   ```

   Docker 镜像使用 `requirements.docker.txt` 中的服务运行依赖。仓库原有的 `requirements.txt` 是开发环境冻结清单，其中混入了互不兼容的 LangChain 0.3/1.x 包，不能直接由 pip 解析安装。

3. 打开：

   - 落地页：<http://127.0.0.1:8000/>
   - 工作台：<http://127.0.0.1:8000/app>
   - API 文档：<http://127.0.0.1:8000/docs>
   - 容器浏览器桌面：<http://127.0.0.1:6080/vnc.html?autoconnect=1&resize=scale>

## Boss 浏览器采集

在工作台点击“启动浏览器”后，打开上面的 noVNC 地址，在容器浏览器中手动登录 Boss。登录状态保存在 `joblab-boss-profile` Docker 卷中，重建容器后仍会保留。

项目不会绕过验证码或风控。如果出现验证页面，请在 noVNC 中手动处理；若平台限制采集，可改用工作台中的手动粘贴 JD 功能。

## 常用命令

```powershell
# 查看状态和日志
docker compose ps
docker compose logs -f joblab

# 停止（保留数据库和登录状态）
docker compose down

# 更新代码后重新构建
docker compose up -d --build
```

如需修改本机端口，可在 `.env` 中加入 `APP_PORT=8080` 或 `NOVNC_PORT=6081`。SQLite 数据和 Boss 浏览器 profile 分别持久化在 `joblab-data` 与 `joblab-boss-profile` 命名卷中。

当前 Compose 默认通过 DaoCloud 镜像前缀拉取 Python 基础镜像，以适配 Docker Hub 在中国网络下经常不可达的情况。如需使用 Docker Hub 官方地址，在 `.env` 中设置：

```dotenv
PYTHON_IMAGE=python:3.12-slim-bookworm
DEBIAN_MIRROR=https://deb.debian.org/debian
DEBIAN_SECURITY_MIRROR=https://deb.debian.org/debian-security
PIP_INDEX_URL=https://pypi.org/simple
```
