# IoT Platform

企业级物联网 SaaS 平台，支持多租户、百万级设备接入、MQTT 实时通信、OTA 固件升级、地图定位、APP 控制和 Web 管理后台。

## 功能特性

- **多租户架构** - 完整的数据隔离和租户管理
- **设备管理** - 设备注册、分组、标签、状态监控
- **MQTT 通信** - 实时数据传输和设备控制
- **OTA 升级** - 固件管理和批量升级
- **地图监控** - GPS 定位和轨迹回放
- **告警系统** - 多级别告警和通知
- **自动化场景** - IF-THEN 规则引擎
- **RBAC 权限** - 基于角色的访问控制
- **TLS 安全** - 双向证书认证

## 技术栈

| 组件 | 技术选型 |
|------|----------|
| APP | Flutter 3.x |
| Web | Vue3 + TypeScript |
| API | Go + Gin |
| MQTT | EMQX |
| 数据库 | PostgreSQL |
| 缓存 | Redis |
| 对象存储 | MinIO |
| 权限 | Casbin |

## 项目结构

```
├── api/                 # Go 后端 API 服务
├── web/                 # Vue3 Web 管理后台
├── app/                 # Flutter APP 用户端
├── docker/              # Docker 部署配置
└── SPEC.md              # 项目规范文档
```

## 快速开始

### 前置要求

- Go 1.21+
- Node.js 20+
- Flutter 3.16+
- Docker & Docker Compose

### 后端 API

```bash
cd api
go mod download
go run ./cmd/server
```

### Web 管理后台

```bash
cd web
npm install
npm run dev
```

### APP

```bash
cd app
flutter pub get
flutter run
```

### Docker 部署

```bash
cd docker
docker-compose up -d
```

## API 文档

启动后访问: `http://localhost:8080/swagger/`

## 默认账户

- 用户名: `admin`
- 密码: `admin123`

## 应用场景

- 智能家居
- 工业物联网
- 智能农业
- GPS 定位器
- 车联网
- 共享设备
- 充电桩
- 能源监测

## License

MIT
