<template>
  <el-card class="device-card" shadow="hover">
    <div class="device-card-header">
      <el-icon :size="32" :color="statusColor"><Connection /></el-icon>
      <status-badge :status="device.status" type="device" />
    </div>
    <div class="device-card-body">
      <h4 class="device-name">{{ device.name }}</h4>
      <p class="device-serial">{{ device.serialNumber }}</p>
      <p class="device-type">{{ deviceTypeLabel }}</p>
    </div>
    <div class="device-card-footer">
      <span class="last-online" v-if="device.lastOnlineTime">
        {{ formatRelativeTime(device.lastOnlineTime) }}
      </span>
      <el-button type="primary" link @click="$emit('detail', device)">查看详情</el-button>
    </div>
  </el-card>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { Device } from '@/types'
import StatusBadge from './StatusBadge.vue'
import { formatRelativeTime } from '@/utils/format'

interface Props {
  device: Device
}

const props = defineProps<Props>()
defineEmits<{
  (e: 'detail', device: Device): void
}>()

const statusColor = computed(() => {
  const colors: Record<string, string> = {
    online: '#67C23A',
    offline: '#909399',
    warning: '#E6A23C',
    fault: '#F56C6C'
  }
  return colors[props.device.status] || '#909399'
})

const deviceTypeLabel = computed(() => {
  const labels: Record<string, string> = {
    gateway: '网关',
    sensor: '传感器',
    actuator: '执行器',
    controller: '控制器',
    camera: '摄像头',
    other: '其他'
  }
  return labels[props.device.type] || props.device.type
})
</script>

<style scoped lang="scss">
.device-card {
  cursor: pointer;
  transition: transform 0.2s, box-shadow 0.2s;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
  }

  .device-card-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
  }

  .device-card-body {
    .device-name {
      font-size: 16px;
      font-weight: 600;
      margin-bottom: 8px;
      color: #303133;
    }

    .device-serial {
      font-size: 13px;
      color: #909399;
      margin-bottom: 4px;
    }

    .device-type {
      font-size: 13px;
      color: #606266;
    }
  }

  .device-card-footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 16px;
    padding-top: 12px;
    border-top: 1px solid #ebeef5;

    .last-online {
      font-size: 12px;
      color: #909399;
    }
  }
}
</style>
