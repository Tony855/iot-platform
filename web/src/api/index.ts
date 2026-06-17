import request from '../utils/request'
import type { ApiResponse, PageResult, PageParams, User, LoginForm, LoginResponse, Tenant, Role, Device, DeviceGroup, Alarm, AlarmRule, Firmware, OtaTask, DashboardStats, DeviceTypeDistribution, AlarmTrend, TelemetryData } from '@/types'

// Auth API
export const authApi = {
  login(data: LoginForm): Promise<ApiResponse<LoginResponse>> {
    return request.post('/auth/login', data)
  },
  logout(): Promise<ApiResponse<void>> {
    return request.post('/auth/logout')
  },
  getUserInfo(): Promise<ApiResponse<User>> {
    return request.get('/auth/userinfo')
  },
  updateProfile(data: Partial<User>): Promise<ApiResponse<void>> {
    return request.put('/auth/profile', data)
  },
  updatePassword(oldPassword: string, newPassword: string): Promise<ApiResponse<void>> {
    return request.post('/auth/password', { oldPassword, newPassword })
  }
}

// Device API
export const deviceApi = {
  list(params: PageParams & { status?: string; type?: string; groupId?: string }): Promise<ApiResponse<PageResult<Device>>> {
    return request.get('/devices', { params })
  },
  getById(id: string): Promise<ApiResponse<Device>> {
    return request.get(`/devices/${id}`)
  },
  create(data: Partial<Device>): Promise<ApiResponse<Device>> {
    return request.post('/devices', data)
  },
  update(id: string, data: Partial<Device>): Promise<ApiResponse<void>> {
    return request.put(`/devices/${id}`, data)
  },
  delete(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/devices/${id}`)
  },
  getTelemetry(id: string, params: { start?: string; end?: string; metric?: string }): Promise<ApiResponse<TelemetryData[]>> {
    return request.get(`/devices/${id}/telemetry`, { params })
  },
  getGroups(): Promise<ApiResponse<DeviceGroup[]>> {
    return request.get('/device-groups')
  },
  createGroup(data: Partial<DeviceGroup>): Promise<ApiResponse<DeviceGroup>> {
    return request.post('/device-groups', data)
  },
  updateGroup(id: string, data: Partial<DeviceGroup>): Promise<ApiResponse<void>> {
    return request.put(`/device-groups/${id}`, data)
  },
  deleteGroup(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/device-groups/${id}`)
  }
}

// Alarm API
export const alarmApi = {
  list(params: PageParams & { status?: string; level?: string }): Promise<ApiResponse<PageResult<Alarm>>> {
    return request.get('/alarms', { params })
  },
  getById(id: string): Promise<ApiResponse<Alarm>> {
    return request.get(`/alarms/${id}`)
  },
  acknowledge(id: string, note?: string): Promise<ApiResponse<void>> {
    return request.post(`/alarms/${id}/acknowledge`, { note })
  },
  resolve(id: string, note: string): Promise<ApiResponse<void>> {
    return request.post(`/alarms/${id}/resolve`, { note })
  },
  getRules(): Promise<ApiResponse<AlarmRule[]>> {
    return request.get('/alarm-rules')
  },
  createRule(data: Partial<AlarmRule>): Promise<ApiResponse<AlarmRule>> {
    return request.post('/alarm-rules', data)
  },
  updateRule(id: string, data: Partial<AlarmRule>): Promise<ApiResponse<void>> {
    return request.put(`/alarm-rules/${id}`, data)
  },
  deleteRule(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/alarm-rules/${id}`)
  },
  toggleRule(id: string, enabled: boolean): Promise<ApiResponse<void>> {
    return request.patch(`/alarm-rules/${id}/toggle`, { enabled })
  }
}

// OTA API
export const otaApi = {
  getFirmwares(params: PageParams & { deviceType?: string }): Promise<ApiResponse<PageResult<Firmware>>> {
    return request.get('/firmwares', { params })
  },
  uploadFirmware(data: FormData): Promise<ApiResponse<Firmware>> {
    return request.post('/firmwares/upload', data, { headers: { 'Content-Type': 'multipart/form-data' } })
  },
  deleteFirmware(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/firmwares/${id}`)
  },
  getTasks(params: PageParams & { status?: string }): Promise<ApiResponse<PageResult<OtaTask>>> {
    return request.get('/ota-tasks', { params })
  },
  createTask(data: { firmwareId: string; deviceIds: string[] }): Promise<ApiResponse<OtaTask>> {
    return request.post('/ota-tasks', data)
  },
  pauseTask(id: string): Promise<ApiResponse<void>> {
    return request.post(`/ota-tasks/${id}/pause`)
  },
  resumeTask(id: string): Promise<ApiResponse<void>> {
    return request.post(`/ota-tasks/${id}/resume`)
  },
  cancelTask(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/ota-tasks/${id}`)
  }
}

// User API
export const userApi = {
  list(params: PageParams & { role?: string; status?: string }): Promise<ApiResponse<PageResult<User>>> {
    return request.get('/users', { params })
  },
  getById(id: string): Promise<ApiResponse<User>> {
    return request.get(`/users/${id}`)
  },
  create(data: Partial<User>): Promise<ApiResponse<User>> {
    return request.post('/users', data)
  },
  update(id: string, data: Partial<User>): Promise<ApiResponse<void>> {
    return request.put(`/users/${id}`, data)
  },
  delete(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/users/${id}`)
  },
  resetPassword(id: string): Promise<ApiResponse<void>> {
    return request.post(`/users/${id}/reset-password`)
  }
}

// Role API
export const roleApi = {
  list(): Promise<ApiResponse<Role[]>> {
    return request.get('/roles')
  },
  getById(id: string): Promise<ApiResponse<Role>> {
    return request.get(`/roles/${id}`)
  },
  create(data: Partial<Role>): Promise<ApiResponse<Role>> {
    return request.post('/roles', data)
  },
  update(id: string, data: Partial<Role>): Promise<ApiResponse<void>> {
    return request.put(`/roles/${id}`, data)
  },
  delete(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/roles/${id}`)
  }
}

// Tenant API
export const tenantApi = {
  list(params: PageParams): Promise<ApiResponse<PageResult<Tenant>>> {
    return request.get('/tenants', { params })
  },
  getById(id: string): Promise<ApiResponse<Tenant>> {
    return request.get(`/tenants/${id}`)
  },
  create(data: Partial<Tenant>): Promise<ApiResponse<Tenant>> {
    return request.post('/tenants', data)
  },
  update(id: string, data: Partial<Tenant>): Promise<ApiResponse<void>> {
    return request.put(`/tenants/${id}`, data)
  },
  delete(id: string): Promise<ApiResponse<void>> {
    return request.delete(`/tenants/${id}`)
  }
}

// Dashboard API
export const dashboardApi = {
  getStats(): Promise<ApiResponse<DashboardStats>> {
    return request.get('/dashboard/stats')
  },
  getDeviceTypeDistribution(): Promise<ApiResponse<DeviceTypeDistribution[]>> {
    return request.get('/dashboard/device-types')
  },
  getAlarmTrend(params: { days?: number }): Promise<ApiResponse<AlarmTrend[]>> {
    return request.get('/dashboard/alarm-trend', { params })
  },
  getRecentAlarms(params?: { limit?: number }): Promise<ApiResponse<Alarm[]>> {
    return request.get('/dashboard/recent-alarms', { params })
  }
}

// Re-export for backward compatibility
export const device = {
  getList: deviceApi.list,
  getById: deviceApi.getById,
  create: deviceApi.create,
  update: deviceApi.update,
  delete: deviceApi.delete,
  getTelemetry: deviceApi.getTelemetry,
  getGroups: deviceApi.getGroups,
  createGroup: deviceApi.createGroup,
  updateGroup: deviceApi.updateGroup,
  deleteGroup: deviceApi.deleteGroup
}

export const alarm = {
  getList: alarmApi.list,
  getById: alarmApi.getById,
  acknowledge: alarmApi.acknowledge,
  resolve: alarmApi.resolve,
  getRules: alarmApi.getRules,
  createRule: alarmApi.createRule,
  updateRule: alarmApi.updateRule,
  deleteRule: alarmApi.deleteRule,
  toggleRule: alarmApi.toggleRule
}

export const ota = {
  getFirmwares: otaApi.getFirmwares,
  uploadFirmware: otaApi.uploadFirmware,
  deleteFirmware: otaApi.deleteFirmware,
  getTasks: otaApi.getTasks,
  createTask: otaApi.createTask,
  pauseTask: otaApi.pauseTask,
  resumeTask: otaApi.resumeTask,
  cancelTask: otaApi.cancelTask
}

export const user = {
  getList: userApi.list,
  getById: userApi.getById,
  create: userApi.create,
  update: userApi.update,
  delete: userApi.delete,
  resetPassword: userApi.resetPassword
}

export const tenant = {
  getList: tenantApi.list,
  getById: tenantApi.getById,
  create: tenantApi.create,
  update: tenantApi.update,
  delete: tenantApi.delete
}

export default {
  auth: authApi,
  device: deviceApi,
  alarm: alarmApi,
  ota: otaApi,
  user: userApi,
  role: roleApi,
  tenant: tenantApi,
  dashboard: dashboardApi
}
