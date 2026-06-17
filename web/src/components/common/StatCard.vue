<template>
  <div class="stat-card" :style="{ borderLeftColor: color }">
    <div class="stat-card-header">
      <span class="stat-card-title">{{ title }}</span>
      <el-icon class="stat-card-icon" :color="color"><component :is="icon" /></el-icon>
    </div>
    <div class="stat-card-value">{{ displayValue }}</div>
    <div class="stat-card-footer" v-if="$slots.footer">
      <slot name="footer" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

interface Props {
  title: string
  value: number | string
  icon?: string
  color?: string
  suffix?: string
}

const props = withDefaults(defineProps<Props>(), {
  icon: 'DataLine',
  color: '#409EFF',
  suffix: ''
})

const displayValue = computed(() => {
  if (typeof props.value === 'number') {
    return props.value.toLocaleString() + props.suffix
  }
  return props.value + props.suffix
})
</script>

<style scoped lang="scss">
.stat-card {
  background: #fff;
  border-radius: 4px;
  padding: 20px;
  border-left: 4px solid;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);

  .stat-card-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;

    .stat-card-title {
      color: #909399;
      font-size: 14px;
    }

    .stat-card-icon {
      font-size: 24px;
      opacity: 0.8;
    }
  }

  .stat-card-value {
    font-size: 28px;
    font-weight: 600;
    color: #303133;
  }

  .stat-card-footer {
    margin-top: 12px;
    padding-top: 12px;
    border-top: 1px solid #ebeef5;
    font-size: 13px;
    color: #909399;
  }
}
</style>
