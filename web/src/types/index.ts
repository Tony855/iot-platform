// User & Auth
export interface User {
  id: string
  username: string
  email: string
  phone?: string
  avatar?: string
  role: 'super_admin' | 'admin' | 'user'
  tenantId?: string
  status: 'active' | 'inactive' | 'disabled'
  createTime: string
  lastLoginTime?: string
}

export interface LoginForm {
  username: string
  password: string
  remember?: boolean
}

export interface LoginResponse {
  token: string
  refreshToken: string
  user: User
}

// Device
export interface Device {
  id: string
  name: string
  serialNumber: string
  type: DeviceType
  status: DeviceStatus
  groupId?: string
  tenantId: string
  location?: GeoLocation
  metadata?: Record<string, unknown>
  lastOnlineTime?: string
  createTime: string
}

export type DeviceType = 'gateway' | 'sensor' | 'actuator' | 'controller' | 'camera' | 'other'
export type DeviceStatus = 'online' | 'offline' | 'warning' | 'fault'

export interface GeoLocation {
  lat: number
  lng: number
  address?: string
}

export interface DeviceGroup {
  id: string
  name: string
  parentId?: string
  children?: DeviceGroup[]
  deviceCount?: number
}

// Telemetry
export interface TelemetryData {
  deviceId: string
  timestamp: string
  metrics: Record<string, number>
}

// Alarm
export interface Alarm {
  id: string
  deviceId: string
  deviceName: string
  type: string
  level: AlarmLevel
  message: string
  status: AlarmStatus
  triggerTime: string
  handleTime?: string
  handleNote?: string
  handleUser?: string
}

export type AlarmLevel = 'critical' | 'major' | 'minor' | 'info'
export type AlarmStatus = 'active' | 'acknowledged' | 'resolved'

export interface AlarmRule {
  id: string
  name: string
  condition: string
  level: AlarmLevel
  enabled: boolean
  notifyTypes: string[]
  createTime: string
}

// OTA
export interface Firmware {
  id: string
  version: string
  name: string
  description?: string
  fileUrl: string
  fileSize: number
  deviceType: DeviceType
  checksum: string
  createTime: string
}

export interface OtaTask {
  id: string
  firmwareId: string
  firmwareVersion: string
  targetDevices: string[]
  status: OtaTaskStatus
  progress: number
  successCount: number
  failCount: number
  startTime: string
  endTime?: string
}

export type OtaTaskStatus = 'pending' | 'running' | 'paused' | 'completed' | 'cancelled'

// Tenant
export interface Tenant {
  id: string
  name: string
  code: string
  status: 'active' | 'inactive'
  contactEmail: string
  contactPhone?: string
  deviceLimit: number
  deviceCount: number
  createTime: string
}

// Role & Permission
export interface Role {
  id: string
  name: string
  code: string
  description?: string
  permissions: string[]
  createTime: string
}

export interface Permission {
  id: string
  name: string
  code: string
  type: 'menu' | 'button' | 'api'
  parentId?: string
  children?: Permission[]
}

// API Response
export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T
}

export interface PageResult<T> {
  list: T[]
  total: number
  page: number
  pageSize: number
}

export interface PageParams {
  page: number
  pageSize: number
  keyword?: string
}

// Dashboard Stats
export interface DashboardStats {
  totalDevices: number
  onlineDevices: number
  offlineDevices: number
  warningDevices: number
  todayAlarms: number
  criticalAlarms: number
}

export interface DeviceTypeDistribution {
  type: DeviceType
  count: number
}

export interface AlarmTrend {
  date: string
  count: number
  criticalCount: number
}
