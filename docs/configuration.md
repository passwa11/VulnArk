# 配置说明

VulnArk 支持通过以下方式进行配置（按常用程度排序）：

1. Docker 部署：使用根目录的 `.env`（Docker Compose 自动读取）
2. 后端配置文件：`backend/config/config.yaml`
3. 数据库存储的系统设置：通过管理端界面配置并持久化

## Docker 环境变量（.env）

`.env` 主要用于容器编排层面的参数（端口与数据库账号信息），对应 `docker-compose.yml` 的变量引用：

- `WEB_PORT`：前端对外端口（默认 80）
- `API_PORT`：后端对外端口（默认 8080）
- `MYSQL_PORT`：MySQL 对外端口（默认 3306）
- `MYSQL_ROOT_PASSWORD`：MySQL root 密码
- `MYSQL_DATABASE`：数据库名
- `MYSQL_USER`：数据库用户名
- `MYSQL_PASSWORD`：数据库密码

可以从示例文件开始：

```bash
cp .env.example .env
```

## 后端配置文件（config.yaml）

后端默认读取 `backend/config/config.yaml`。Docker 镜像内会使用 `backend/config/config.docker.yaml` 作为默认配置模板。

常见可调整项包括：

- 服务器监听地址与端口
- 数据库类型与连接参数
- JWT 认证与安全相关配置
- 日志与运行模式
- 扫描/通知/AI 等集成配置
