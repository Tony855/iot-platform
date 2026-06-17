<template>
  <div class="alarm-item" :class="[`level-${alarm.level}`]">
    <div class="alarm-item-header">
      <alarm-level :level="alarm.level" />
      <span class="alarm-time">{{ formatDate(alarm.triggerTime) }}</span>
    </div>
    <div class="alarm-item-body">
      <p class="alarm-message">{{ alarm.message }}</p>
      <p class="alarm-device">{{ alarm.deviceName }}</p>
    </div>
    <div class="alarm-item-footer">
      <status-badge :status="alarm.status" type="alarm" />
      <el-button 
        v-if="alarm.status === 'active'" 
        type="primary" 
        link 
        size="small"
        @click="$emit('acknowledge', alarm)"
      >
        确认
      </el-button>
      <el-button 
        v-if="alarm.status === 'acknowledged'" 
        type="success" 
        link 
        size="small"
        @click="$emit('resolve', alarm)"
      >
        处理
      </el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { Alarm } from '@/types'
import StatusBadge from '@/components/common/StatusBadge.vue'
import AlarmLevel from './AlarmLevel.vue'
import { formatDate } from '@/utils/format'

interface Props {
  alarm: Alarm
}

defineProps<Props>()
defineEmits<{
  (e: 'acknowledge', alarm: Alarm): void
  (e: 'resolve', alarm: Alarm): void
}>()
</script>

<style scoped lang="scss">
.alarm-item {
  padding: 16px;
  border-radius: 4px;
  background: #fff;
  border-left: 4px solid;
  margin-bottom: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);

  &.level-critical {
    border-left-color: #F56C6C;
    background: #fef0f0;
  }

  &.level-major {
    border-left-color: #E6A23C;
    background: #fdf6ec;
  }

  &.level-minor {
    border-left-color: #909399;
    background: #f4f4f5;
  }

  &.level-info {
    border-left-color: #409EFF;
    background: #ecf5ff;
  }

  .alarm-item-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;

    .alarm-time {
      font-size: 13px;
      color: #909399;
    }
  }

  .alarm-item-body {
    margin-bottom: 12px;

    .alarm-message {
      font-size: 14px;
      color: #303133;
      margin-bottom: 4px;
    }

    .alarm-device {
      font-size: 13px;
      color: #606266;
    }
  }

  .alarm-item-footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
}
</style>
