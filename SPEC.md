# IoT SaaS Platform Specification

## 1. 项目概述

### 项目名称
IoT Platform - 企业级物联网SaaS平台

### 核心功能
多租户、百万级设备接入、MQTT实时通信、OTA固件升级、地图定位、APP控制、Web管理后台

### 目标场景
智能家居、工业物联网、智能农业、GPS定位器、车联网、共享设备、充电桩、能源监测

---

## 2. 技术架构

### 2.1 技术栈

| 组件 | 技术选型 |
|------|----------|
| APP | Flutter 3.x |
| Web | Vue3 + TypeScript + Vite |
| API | Go + Gin |
| MQTT Broker | EMQX |
| 数据库 | PostgreSQL |
| 缓存 | Redis |
| 对象存储 | MinIO |
| 权限管理 | Casbin |
| 消息队列 | Kafka |
| 时序数据库 | ClickHouse |
| 监控 | Grafana + Prometheus |
| 容器化 | Docker + Kubernetes |

### 2.2 系统架构

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter APP                          │
│                    Vue3 Web                             │
└─────────────────────┬───────────────────────────────────┘
                      │
              ┌───────▼────────┐
              │  API Gateway   │
              │   (Go+Gin)     │
              └───────┬────────┘
                      │
    ┌─────────────────┼─────────────────┐
    │                 │                 │
┌───▼───┐      ┌──────▼─────┐    ┌──────▼──────┐
│ Auth  │      │  Device    │    │    OTA      │
│Service│      │  Service   │    │   Service   │
└───┬───┘      └──────┬─────┘    └──────┬──────┘
    │                 │                 │
┌───▼───┐      ┌──────▼─────┐    ┌──────▼──────┐
│ User  │      │   Alarm    │    │   Tenant    │
│Service│      │  Service   │    │   Service   │
└───┬───┘      └──────┬─────┘    └──────┬──────┘
    │                 │                 │
    └────────┬────────┴────────┬─────────┘
             │                 │
      ┌──────▼──────┐   ┌──────▼──────┐
      │    EMQX     │   │ PostgreSQL  │
      │   Cluster   │   │    Redis    │
      └─────────────┘   └─────────────┘
```

---

## 3. 多租户设计

### 3.1 租户结构

```
Tenant A
 ├── User A1
 ├── User A2
 ├── Device A1
 ├── Device A2
 └── Device A3

Tenant B
 ├── User B1
 ├── Device B1
 └── Device B2
```

### 3.2 数据隔离
- 所有数据带 `tenant_id`
- 实现逻辑隔离
- 支持数据迁移

---

## 4. RBAC权限管理

### 4.1 角色定义

| 角色 | 描述 |
|------|------|
| SuperAdmin | 超级管理员，系统级权限 |
| TenantAdmin | 租户管理员，租户内全部权限 |
| Operator | 操作员，设备管理权限 |
| User | 普通用户，基础查看权限 |
| Viewer | 访客，只读权限 |

### 4.2 权限清单

| 权限 | 描述 |
|------|------|
| device:view | 设备查看 |
| device:edit | 设备编辑 |
| device:delete | 设备删除 |
| device:control | 设备控制 |
| user:manage | 用户管理 |
| ota:publish | OTA发布 |
| alarm:view | 告警查看 |
| alarm:manage | 告警管理 |
| tenant:manage | 租户管理 |

---

## 5. MQTT架构

### 5.1 Topic规范

| Topic | 方向 | 描述 |
|-------|------|------|
| device/{id}/status | 设备→服务器 | 设备状态 |
| device/{id}/telemetry | 设备→服务器 | 遥测数据 |
| device/{id}/control | 服务器→设备 | 控制指令 |
| device/{id}/event | 设备→服务器 | 事件上报 |
| ota/{id} | 服务器→设备 | OTA升级 |

### 5.2 消息格式 (JSON)

```json
{
  "device_id": "string",
  "timestamp": 1234567890,
  "type": "telemetry|status|event",
  "data": {}
}
```

---

## 6. TLS双向认证

### 6.1 证书结构

```
Root CA
├── Device001.crt
├── Device002.crt
├── Device003.crt
└── Server.crt
```

### 6.2 MQTT TLS端口
- 端口：8883
- 认证方式：双向TLS认证

---

## 7. 数据库设计

### 7.1 核心表结构

#### tenants (租户表)
```sql
CREATE TABLE tenants (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(100) UNIQUE NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    settings JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

#### users (用户表)
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50),
    role VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

#### devices (设备表)
```sql
CREATE TABLE devices (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    name VARCHAR(255) NOT NULL,
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    type VARCHAR(50),
    model VARCHAR(100),
    status VARCHAR(20) DEFAULT 'offline',
    location JSONB,
    metadata JSONB,
    last_seen TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

#### device_groups (设备分组表)
```sql
CREATE TABLE device_groups (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    name VARCHAR(255) NOT NULL,
    parent_id UUID REFERENCES device_groups(id),
    description TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### alarms (告警表)
```sql
CREATE TABLE alarms (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    device_id UUID REFERENCES devices(id),
    level VARCHAR(20) NOT NULL,
    type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    acknowledged_at TIMESTAMP,
    resolved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### firmwares (固件表)
```sql
CREATE TABLE firmwares (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    name VARCHAR(255) NOT NULL,
    version VARCHAR(50) NOT NULL,
    device_type VARCHAR(50),
    file_path VARCHAR(500),
    file_size BIGINT,
    checksum VARCHAR(64),
    description TEXT,
    status VARCHAR(20) DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### ota_tasks (OTA任务表)
```sql
CREATE TABLE ota_tasks (
    id UUID PRIMARY KEY,
    tenant_id UUID REFERENCES tenants(id),
    firmware_id UUID REFERENCES firmwares(id),
    name VARCHAR(255) NOT NULL,
    strategy VARCHAR(20) DEFAULT 'immediate',
    status VARCHAR(20) DEFAULT 'pending',
    progress INT DEFAULT 0,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);
```

---

## 8. API设计

### 8.1 认证相关

| 方法 | 路径 | 描述 |
|------|------|------|
| POST | /api/v1/auth/login | 用户登录 |
| POST | /api/v1/auth/register | 用户注册 |
| POST | /api/v1/auth/refresh | 刷新Token |
| POST | /api/v1/auth/logout | 登出 |

### 8.2 设备相关

| 方法 | 路径 | 描述 |
|------|------|------|
| GET | /api/v1/devices | 获取设备列表 |
| POST | /api/v1/devices | 创建设备 |
| GET | /api/v1/devices/{id} | 获取设备详情 |
| PUT | /api/v1/devices/{id} | 更新设备 |
| DELETE | /api/v1/devices/{id} | 删除设备 |
| POST | /api/v1/devices/{id}/control | 控制设备 |
| GET | /api/v1/devices/{id}/telemetry | 获取遥测数据 |

### 8.3 告警相关

| 方法 | 路径 | 描述 |
|------|------|------|
| GET | /api/v1/alarms | 获取告警列表 |
| PUT | /api/v1/alarms/{id}/acknowledge | 确认告警 |
| PUT | /api/v1/alarms/{id}/resolve | 解决告警 |

### 8.4 OTA相关

| 方法 | 路径 | 描述 |
|------|------|------|
| GET | /api/v1/otas | 获取固件列表 |
| POST | /api/v1/otas | 上传固件 |
| POST | /api/v1/otas/{id}/deploy | 部署固件 |
| GET | /api/v1/otas/{id}/tasks | 获取升级任务 |

### 8.5 租户相关

| 方法 | 路径 | 描述 |
|------|------|------|
| GET | /api/v1/tenants | 获取租户列表 |
| POST | /api/v1/tenants | 创建租户 |
| GET | /api/v1/tenants/{id} | 获取租户详情 |
| PUT | /api/v1/tenants/{id} | 更新租户 |

---

## 9. Flutter APP设计

### 9.1 页面结构

```
├── 启动页 (SplashScreen)
├── 登录注册
│   ├── LoginPage
│   ├── RegisterPage
│   └── ForgotPasswordPage
├── 首页 (HomePage)
│   ├── 设备统计卡片
│   ├── 快捷入口
│   └── 告警列表
├── 设备管理
│   ├── DeviceListPage
│   ├── DeviceDetailPage
│   ├── DeviceControlPage
│   └── DeviceMapPage
├── 地图中心 (MapPage)
├── 消息中心 (MessagePage)
├── OTA中心 (OTAPage)
├── 自动化场景 (ScenePage)
└── 个人中心 (ProfilePage)
```

### 9.2 核心功能

#### 首页
- 在线设备数
- 离线设备数
- 告警设备数
- 今日消息数
- 快捷入口

#### 设备详情
- 温度、湿度、电压、电流、功率、信号强度
- 实时数据更新 (MQTT)

#### 设备控制
- 继电器开关
- PWM调光
- 电机控制
- 阀门控制

#### 实时曲线
- 支持1小时、24小时、7天、30天
- 温度、湿度、电压、电流、功率

#### 自动化场景
- IF-THEN规则
- 定时任务
- 设备联动
- 告警联动

---

## 10. Vue3 Web管理后台设计

### 10.1 页面结构

```
├── 登录页
├── Dashboard (仪表盘)
├── 设备管理
│   ├── 设备列表
│   ├── 设备详情
│   └── 设备分组
├── 告警管理
│   ├── 告警列表
│   └── 告警规则
├── OTA管理
│   ├── 固件列表
│   └── 升级任务
├── 用户管理
│   ├── 用户列表
│   └── 角色管理
├── 租户管理
├── 地图监控
├── 系统设置
└── 个人设置
```

---

## 11. 自动化场景规则

### 11.1 规则格式

```json
{
  "name": "高温告警",
  "enabled": true,
  "conditions": [
    {
      "type": "device_telemetry",
      "device_id": "xxx",
      "metric": "temperature",
      "operator": ">",
      "value": 35
    }
  ],
  "actions": [
    {
      "type": "device_control",
      "device_id": "yyy",
      "command": "fan_on"
    },
    {
      "type": "send_alarm",
      "level": "warning",
      "message": "温度过高"
    }
  ]
}
```

### 11.2 支持的条件类型
- 设备遥测数据
- 设备状态变化
- 定时触发
- 告警触发

### 11.3 支持的动作类型
- 设备控制
- 发送告警
- 发送通知
- HTTP Webhook

---

## 12. 安全体系

### 12.1 认证
- JWT Access Token (15分钟有效期)
- Refresh Token (7天有效期)
- TLS/SSL传输加密

### 12.2 授权
- RBAC权限模型
- Casbin策略引擎
- 资源级别的权限控制

### 12.3 双因素认证
- Google Authenticator
- TOTP算法

---

## 13. 部署架构

### 13.1 Docker Compose 部署

```yaml
services:
  api:
    build: ./api
    ports:
      - "8080:8080"

  mqtt:
    image: emqx/emqx:latest
    ports:
      - "1883:1883"
      - "8883:8883"

  postgres:
    image: postgres:15
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7
    ports:
      - "6379:6379"

  minio:
    image: minio/minio
    ports:
      - "9000:9000"
```

### 13.2 Kubernetes 部署
- 支持自动扩容
- 滚动更新
- 高可用部署

---

## 14. 项目目录结构

```
/workspace/
├── SPEC.md
├── api/                          # Go API 服务
│   ├── cmd/
│   ├── internal/
│   ├── pkg/
│   ├── configs/
│   └── main.go
├── web/                          # Vue3 Web 管理后台
│   ├── src/
│   ├── public/
│   └── package.json
├── app/                          # Flutter APP
│   ├── lib/
│   ├── test/
│   └── pubspec.yaml
├── docker/                      # Docker 配置
├── k8s/                         # Kubernetes 配置
└── docs/                        # 文档
```

---

## 15. 验收标准

### 15.1 功能验收
- [ ] 多租户数据隔离正常
- [ ] 用户登录注册功能正常
- [ ] 设备CRUD操作正常
- [ ] MQTT消息收发正常
- [ ] 告警触发和通知正常
- [ ] OTA升级流程正常
- [ ] 地图显示正常
- [ ] 自动化场景执行正常

### 15.2 技术验收
- [ ] API响应时间 < 200ms
- [ ] 支持100万设备接入
- [ ] MQTT连接稳定
- [ ] TLS双向认证正常
- [ ] 权限控制精确

### 15.3 安全验收
- [ ] JWT认证正常
- [ ] 密码加密存储
- [ ] SQL注入防护
- [ ] XSS防护
- [ ] CORS配置正确
