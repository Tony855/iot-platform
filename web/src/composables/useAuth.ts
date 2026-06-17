import { computed } from 'vue'
import { useAuthStore } from '@/stores/auth'

export function useAuth() {
  const authStore = useAuthStore()

  const isLoggedIn = computed(() => authStore.isLoggedIn)
  const isAdmin = computed(() => authStore.isAdmin)
  const isSuperAdmin = computed(() => authStore.isSuperAdmin)
  const currentUser = computed(() => authStore.user)

  async function login(username: string, password: string, remember?: boolean) {
    return authStore.login({ username, password, remember })
  }

  async function logout() {
    await authStore.logout()
  }

  function hasPermission(_permission: string): boolean {
    const user = authStore.user
    if (!user) return false
    if (user.role === 'super_admin') return true
    return false
  }

  return {
    isLoggedIn,
    isAdmin,
    isSuperAdmin,
    currentUser,
    login,
    logout,
    hasPermission
  }
}
