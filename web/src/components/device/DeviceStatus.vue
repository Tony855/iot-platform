<template>
  <div class="device-status">
    <el-tag :type="statusType" effect="dark" size="small">
      <el-icon><component :is="statusIcon" /></el-icon>
      {{ statusLabel }}
    </el-tag>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { DeviceStatus } from '@/types'

interface Props {
  status: DeviceStatus
  showIcon?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  showIcon: true
})

type TagType = 'success' | 'warning' | 'info' | 'danger' | 'primary' | undefined

const statusType = computed((): TagType => {
  const types: Record<DeviceStatus, TagType> = {
    online: 'success',
    offline: 'info',
    warning: 'warning',
    fault: 'danger'
  }
  return types[props.status]
})

const statusIcon = computed(() => {
  const icons: Record<DeviceStatus, string> = {
    online: 'CircleCheck',
    offline: 'CircleClose',
    warning: 'WarningFilled',
    fault: 'CloseBold'
  }
  return icons[props.status]
})

const statusLabel = computed(() => {
  const labels: Record<DeviceStatus, string> = {
    online: '在线',
    offline: '离线',
    warning: '告警',
    fault: '故障'
  }
  return labels[props.status]
})
</script>

<style scoped lang="scss">
.device-status {
  display: inline-flex;
  align-items: center;
}
</style>
