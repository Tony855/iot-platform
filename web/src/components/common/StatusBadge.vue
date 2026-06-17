<template>
  <el-tag :type="typeMap[status]" :effect="effect" size="small">
    {{ label }}
  </el-tag>
</template>

<script setup lang="ts">
import { computed } from 'vue'

interface Props {
  status: string
  type?: 'online' | 'device' | 'alarm' | 'ota'
}

const props = withDefaults(defineProps<Props>(), {
  type: 'device'
})

type TagType = 'success' | 'warning' | 'info' | 'danger' | 'primary' | undefined

const typeMap: Record<string, TagType> = {
  online: 'success',
  offline: 'info',
  warning: 'warning',
  fault: 'danger',
  active: 'danger',
  acknowledged: 'warning',
  resolved: 'success',
  pending: 'info',
  running: 'primary',
  paused: 'warning',
  completed: 'success',
  cancelled: 'info',
  critical: 'danger',
  major: 'warning',
  minor: 'info',
  info: 'info'
}

const label = computed(() => {
  const labels: Record<string, string> = {
    online: '在线',
    offline: '离线',
    warning: '告警',
    fault: '故障',
    active: '活跃',
    acknowledged: '已确认',
    resolved: '已解决',
    pending: '待处理',
    running: '进行中',
    paused: '已暂停',
    completed: '已完成',
    cancelled: '已取消',
    critical: '严重',
    major: '重要',
    minor: '一般',
    info: '提示'
  }
  return labels[props.status] || props.status
})

const effect = computed(() => {
  return ['active', 'critical', 'running'].includes(props.status) ? 'dark' : 'light'
})
</script>
