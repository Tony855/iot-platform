import { createRouter, createWebHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const routes: RouteRecordRaw[] = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/auth/Login.vue'),
    meta: { title: '登录', requiresAuth: false }
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('@/views/auth/Register.vue'),
    meta: { title: '注册', requiresAuth: false }
  },
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('@/views/dashboard/Dashboard.vue'),
        meta: { title: '仪表盘', icon: 'Odometer' }
      },
      {
        path: 'devices',
        name: 'DeviceList',
        component: () => import('@/views/device/DeviceList.vue'),
        meta: { title: '设备管理', icon: 'Connection' }
      },
      {
        path: 'devices/:id',
        name: 'DeviceDetail',
        component: () => import('@/views/device/DeviceDetail.vue'),
        meta: { title: '设备详情', hidden: true }
      },
      {
        path: 'device-groups',
        name: 'DeviceGroup',
        component: () => import('@/views/device/DeviceGroup.vue'),
        meta: { title: '设备分组', icon: 'Folder' }
      },
      {
        path: 'alarms',
        name: 'AlarmList',
        component: () => import('@/views/alarm/AlarmList.vue'),
        meta: { title: '告警列表', icon: 'Bell' }
      },
      {
        path: 'alarm-rules',
        name: 'AlarmRule',
        component: () => import('@/views/alarm/AlarmRule.vue'),
        meta: { title: '告警规则', icon: 'Setting' }
      },
      {
        path: 'firmwares',
        name: 'FirmwareList',
        component: () => import('@/views/ota/FirmwareList.vue'),
        meta: { title: '固件列表', icon: 'Upload' }
      },
      {
        path: 'ota-tasks',
        name: 'OtaTask',
        component: () => import('@/views/ota/OtaTask.vue'),
        meta: { title: '升级任务', icon: 'Refresh' }
      },
      {
        path: 'users',
        name: 'UserList',
        component: () => import('@/views/user/UserList.vue'),
        meta: { title: '用户管理', icon: 'User' }
      },
      {
        path: 'roles',
        name: 'RoleManage',
        component: () => import('@/views/user/RoleManage.vue'),
        meta: { title: '角色管理', icon: 'Key' }
      },
      {
        path: 'tenants',
        name: 'TenantList',
        component: () => import('@/views/tenant/TenantList.vue'),
        meta: { title: '租户管理', icon: 'OfficeBuilding', requiresAdmin: true }
      },
      {
        path: 'map',
        name: 'MapMonitor',
        component: () => import('@/views/map/MapMonitor.vue'),
        meta: { title: '地图监控', icon: 'MapLocation' }
      },
      {
        path: 'profile',
        name: 'Profile',
        component: () => import('@/views/profile/Profile.vue'),
        meta: { title: '个人设置', icon: 'UserFilled' }
      }
    ]
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/'
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, _from, next) => {
  document.title = `${to.meta.title || 'IoT Platform'} - IoT Platform`

  const authStore = useAuthStore()
  const requiresAuth = to.meta.requiresAuth !== false
  const requiresAdmin = to.meta.requiresAdmin as boolean

  if (requiresAuth && !authStore.isLoggedIn) {
    next({ name: 'Login', query: { redirect: to.fullPath } })
    return
  }

  if (requiresAdmin && !authStore.isAdmin) {
    next({ name: 'Dashboard' })
    return
  }

  if ((to.name === 'Login' || to.name === 'Register') && authStore.isLoggedIn) {
    next({ name: 'Dashboard' })
    return
  }

  next()
})

export default router
