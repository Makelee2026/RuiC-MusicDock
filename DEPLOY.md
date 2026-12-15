# RuiC-MusicDock 部署说明

本地优先的多音源音乐搜索与下载工作台（Python + FastAPI + 无构建前端）。
无需 ffmpeg、无需 Node.js，只要 Python 3.11+。

> 本项目是**单用户本地工具，没有鉴权**，默认只监听 `127.0.0.1`。
> 若要在服务器/容器里跑，请放在 VPN / 防火墙 / IP 白名单之后，**不要直接暴露公网**。

## 方式一：本机直接跑（最快，推荐）

**Windows**（双击即可）：
```
deploy-windows.bat
```
浏览器自动打开 `http://127.0.0.1:8765`。

**macOS / Linux**：
```bash
python3.12 -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"
musicdock serve            # 或 musicdock serve --no-open
```

命令行搜索/下载：
```bash
musicdock search "晴天 周杰伦"
musicdock download "晴天 周杰伦" --quality lossless
```

## 方式二：Docker 容器（适合服务器部署）

```bash
docker build -t ruic-musicdock .
docker run -d --name musicdock \
  -p 8765:8765 \
  -v musicdock-data:/data \
  -e MUSICDOCK_HOST=0.0.0.0 \
  ruic-musicdock
# 访问 http://<服务器IP>:8765
```
数据（曲库 / 缓存 / 下载）都在 `/data`，挂 volume 后容器重建不丢。

## 方式三：GitHub Actions（CI / 推送镜像）

仓库里已带 `.github/workflows/deploy.yml`：
1. 装 Python 3.12 + 依赖，跑全部测试（46 项）；
2. 起服务并断言 `/api/health` 健康；
3. 构建 Docker 镜像并做容器内 smoke test；
4. 可选：推到 GHCR（在仓库 Settings → Variables 里设 `ENABLE_DEPLOY=true` 与 `DOCKER_REGISTRY` 后启用）。

## 常见问题

- **端口占用**：`MUSICDOCK_PORT=8766` 换一个，或代码会自动往后找空闲端口。
- **海外音源（FMA / 互联网档案馆）连不上**：默认只影响它自己，国内音源（网易云/酷我/5sing 等）正常。要能访问 archive.org 才可用，可加代理。
- **网易云无损依赖公开聚合镜像**：镜像临时 503 时会自动回落到官方 320K，再不行回落 128K。
- **路径 260 字符限制（Windows）**：下载目录别放太深，建议 `D:\Music\MusicDock`。
- **WebView2 桌面版**：需要 Microsoft Edge WebView2 Runtime（Win10/11 一般自带）。

## 目录

| 文件 | 说明 |
| --- | --- |
| `musicdock/` | FastAPI 后端（搜索/下载/曲库/SSE/音源适配器） |
| `web/` | 无构建 Web 前端（index.html + app.js + styles.css） |
| `tests/` | 46 项单元/API 测试 |
| `Dockerfile` | 容器镜像 |
| `.github/workflows/deploy.yml` | CI/部署流水线 |
| `deploy-windows.bat` | Windows 一键部署 |
