<template>
  <el-tag :type="levelType" size="small">
    {{ levelLabel }}
  </el-tag>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { AlarmLevel } from '@/types'

interface Props {
  level: AlarmLevel
}

const props = defineProps<Props>()

type TagType = 'success' | 'warning' | 'info' | 'danger' | 'primary' | undefined

const levelType = computed((): TagType => {
  const types: Record<AlarmLevel, TagType> = {
    critical: 'danger',
    major: 'warning',
    minor: 'info',
    info: 'info'
  }
  return types[props.level]
})

const levelLabel = computed(() => {
  const labels: Record<AlarmLevel, string> = {
    critical: '严重',
    major: '重要',
    minor: '一般',
    info: '提示'
  }
  return labels[props.level]
})
</script>
