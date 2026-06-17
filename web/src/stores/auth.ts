import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { User } from '@/types'
import { authApi } from '@/api'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem('token'))
  const user = ref<User | null>(getStoredUser())

  const isLoggedIn = computed(() => !!token.value)
  const isSuperAdmin = computed(() => user.value?.role === 'super_admin')
  const isAdmin = computed(() => user.value?.role === 'admin' || user.value?.role === 'super_admin')

  function getStoredUser(): User | null {
    const userStr = localStorage.getItem('user')
    return userStr ? JSON.parse(userStr) : null
  }

  function setUser(userData: User) {
    localStorage.setItem('user', JSON.stringify(userData))
  }

  async function login(loginForm: { username: string; password: string; remember?: boolean }) {
    const res = await authApi.login(loginForm)
    token.value = res.data?.token || localStorage.getItem('token')
    user.value = res.data?.user
    if (res.data?.user) {
      setUser(res.data.user)
    }
    return res
  }

  async function logout() {
    try {
      await authApi.logout()
    } finally {
      token.value = null
      user.value = null
      localStorage.removeItem('token')
      localStorage.removeItem('refreshToken')
      localStorage.removeItem('user')
    }
  }

  async function fetchUserInfo() {
    try {
      const res = await authApi.getUserInfo()
      user.value = res.data
      if (res.data) {
        setUser(res.data)
      }
    } catch {
      logout()
    }
  }

  function updateUser(updates: Partial<User>) {
    if (user.value) {
      user.value = { ...user.value, ...updates }
      setUser(user.value)
    }
  }

  return {
    token,
    user,
    isLoggedIn,
    isSuperAdmin,
    isAdmin,
    login,
    logout,
    fetchUserInfo,
    updateUser
  }
})
