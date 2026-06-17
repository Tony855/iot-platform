import { defineStore } from 'pinia'
import { ref } from 'vue'

export interface MenuItem {
  path: string
  name: string
  icon?: string
  children?: MenuItem[]
}

export const useAppStore = defineStore('app', () => {
  const sidebarCollapsed = ref(false)
  const activeMenu = ref('')

  function toggleSidebar() {
    sidebarCollapsed.value = !sidebarCollapsed.value
  }

  function setActiveMenu(path: string) {
    activeMenu.value = path
  }

  return {
    sidebarCollapsed,
    activeMenu,
    toggleSidebar,
    setActiveMenu
  }
})
