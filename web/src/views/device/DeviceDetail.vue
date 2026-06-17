<template>
  <div class="device-detail">
    <div class="page-header">
      <el-button @click="$router.back()">
        <el-icon><ArrowLeft /></el-icon>
        返回
      </el-button>
      <h2 class="page-title">设备详情</h2>
    </div>

    <div v-loading="loading">
      <el-row :gutter="20">
        <el-col :span="8">
          <div class="page-container">
            <h3 class="section-title">基本信息</h3>
            <el-descriptions :column="1" border>
              <el-descriptions-item label="设备名称">{{ device.name }}</el-descriptions-item>
              <el-descriptions-item label="序列号">{{ device.serialNumber }}</el-descriptions-item>
              <el-descriptions-item label="设备类型">{{ getDeviceTypeLabel(device.type) }}</el-descriptions-item>
              <el-descriptions-item label="设备状态">
                <status-badge :status="device.status" type="device" />
              </el-descriptions-item>
              <el-descriptions-item label="创建时间">{{ formatDate(device.createTime) }}</el-descriptions-item>
              <el-descriptions-item label="最后在线">
                {{ device.lastOnlineTime ? formatDate(device.lastOnlineTime) : '-' }}
              </el-descriptions-item>
            </el-descriptions>
          </div>
        </el-col>

        <el-col :span="16">
          <div class="page-container">
            <div class="section-header">
              <h3 class="section-title">遥测数据</h3>
              <div class="time-range">
                <el-select v-model="timeRange" style="width: 150px" @change="loadTelemetry">
                  <el-option label="最近1小时" value="1h" />
                  <el-option label="最近6小时" value="6h" />
                  <el-option label="最近24小时" value="24h" />
                  <el-option label="最近7天" value="7d" />
                </el-select>
              </div>
            </div>

            <div class="metric-selector">
              <el-checkbox-group v-model="selectedMetrics" @change="loadTelemetry">
                <el-checkbox v-for="m in availableMetrics" :key="m" :label="m">{{ m }}</el-checkbox>
              </el-checkbox-group>
            </div>

            <telemetry-chart :data="telemetryData" :height="'300px'" />
          </div>
        </el-col>
      </el-row>

      <el-row :gutter="20" class="mt-20">
        <el-col :span="24">
          <div class="page-container">
            <h3 class="section-title">设备位置</h3>
            <div v-if="device.location" class="location-info">
              <p>经度: {{ device.location.lng }}</p>
              <p>纬度: {{ device.location.lat }}</p>
              <p v-if="device.location.address">地址: {{ device.location.address }}</p>
            </div>
            <el-empty v-else description="暂无位置信息" />
          </div>
        </el-col>
      </el-row>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import StatusBadge from '@/components/common/StatusBadge.vue'
import TelemetryChart from '@/components/device/TelemetryChart.vue'
import { device as deviceApi } from '@/api'
import { formatDate } from '@/utils/format'
import type { Device, TelemetryData } from '@/types'

const route = useRoute()

const loading = ref(false)
const deviceId = computed(() => route.params.id as string)

const device = ref<Device>({} as Device)
const telemetryData = ref<TelemetryData[]>([])
const timeRange = ref('24h')
const selectedMetrics = ref<string[]>([])
const availableMetrics = ref<string[]>(['temperature', 'humidity', 'pressure', 'battery'])

function getDeviceTypeLabel(type: string): string {
  const labels: Record<string, string> = {
    gateway: '网关',
    sensor: '传感器',
    actuator: '执行器',
    controller: '控制器',
    camera: '摄像头',
    other: '其他'
  }
  return labels[type] || type
}

async function loadDevice() {
  loading.value = true
  try {
    const res = await deviceApi.getById(deviceId.value)
    device.value = res.data
  } catch (error) {
    console.error('Failed to load device:', error)
  } finally {
    loading.value = false
  }
}

async function loadTelemetry() {
  try {
    const res = await deviceApi.getTelemetry(deviceId.value, {
      start: getStartTime(),
      metric: selectedMetrics.value.join(',')
    })
    telemetryData.value = res.data
    if (res.data.length > 0) {
      availableMetrics.value = Object.keys(res.data[0].metrics)
      if (selectedMetrics.value.length === 0) {
        selectedMetrics.value = availableMetrics.value.slice(0, 2)
      }
    }
  } catch (error) {
    console.error('Failed to load telemetry:', error)
  }
}

function getStartTime(): string {
  const now = new Date()
  const ranges: Record<string, number> = {
    '1h': 60 * 60 * 1000,
    '6h': 6 * 60 * 60 * 1000,
    '24h': 24 * 60 * 60 * 1000,
    '7d': 7 * 24 * 60 * 60 * 1000
  }
  return new Date(now.getTime() - (ranges[timeRange.value] || ranges['24h'])).toISOString()
}

onMounted(() => {
  loadDevice()
  loadTelemetry()
})
</script>

<style scoped lang="scss">
.device-detail {
  .section-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 16px;
  }

  .section-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;

    .section-title {
      margin-bottom: 0;
    }
  }

  .metric-selector {
    margin-bottom: 16px;

    .el-checkbox {
      margin-right: 16px;
    }
  }

  .location-info {
    p {
      margin-bottom: 8px;
      color: #606266;
    }
  }
}
</style>
