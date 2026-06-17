<template>
  <div class="map-monitor">
    <div class="page-header">
      <h2 class="page-title">地图监控</h2>
      <div class="map-controls">
        <el-select v-model="filterStatus" placeholder="设备状态" clearable style="width: 120px" @change="loadDevices">
          <el-option label="在线" value="online" />
          <el-option label="离线" value="offline" />
          <el-option label="告警" value="warning" />
        </el-select>
        <el-button @click="fitBounds">
          <el-icon><FullScreen /></el-icon>
          适应窗口
        </el-button>
      </div>
    </div>

    <div class="map-container" ref="mapContainer"></div>

    <el-drawer v-model="drawerVisible" :title="selectedDevice?.name" size="400px">
      <div v-if="selectedDevice" class="device-drawer">
        <el-descriptions :column="1" border>
          <el-descriptions-item label="序列号">{{ selectedDevice.serialNumber }}</el-descriptions-item>
          <el-descriptions-item label="设备类型">{{ getDeviceTypeLabel(selectedDevice.type) }}</el-descriptions-item>
          <el-descriptions-item label="设备状态">
            <status-badge :status="selectedDevice.status" type="device" />
          </el-descriptions-item>
          <el-descriptions-item label="最后在线">
            {{ selectedDevice.lastOnlineTime ? formatDate(selectedDevice.lastOnlineTime) : '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="位置">
            {{ selectedDevice.location?.address || `${selectedDevice.location?.lat}, ${selectedDevice.location?.lng}` }}
          </el-descriptions-item>
        </el-descriptions>

        <el-divider />

        <h4>遥测数据</h4>
        <div class="telemetry-info">
          <el-row :gutter="12">
            <el-col :span="12" v-for="(value, key) in latestTelemetry" :key="key">
              <div class="telemetry-item">
                <span class="telemetry-label">{{ key }}</span>
                <span class="telemetry-value">{{ value }}</span>
              </div>
            </el-col>
          </el-row>
        </div>

        <el-divider />

        <el-button type="primary" @click="goToDevice">查看设备详情</el-button>
      </div>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import maplibregl from 'maplibre-gl'
import 'maplibre-gl/dist/maplibre-gl.css'
import StatusBadge from '@/components/common/StatusBadge.vue'
import { device } from '@/api'
import { formatDate } from '@/utils/format'
import type { Device } from '@/types'

const router = useRouter()

const mapContainer = ref<HTMLDivElement>()
const drawerVisible = ref(false)
const selectedDevice = ref<Device | null>(null)
const filterStatus = ref('')
const latestTelemetry = ref<Record<string, number>>({})

let map: maplibregl.Map | null = null
const markers: maplibregl.Marker[] = []
const devices = ref<Device[]>([])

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

function getMarkerColor(status: string): string {
  const colors: Record<string, string> = {
    online: '#67C23A',
    offline: '#909399',
    warning: '#E6A23C',
    fault: '#F56C6C'
  }
  return colors[status] || '#909399'
}

function createMarkerElement(device: Device): HTMLDivElement {
  const el = document.createElement('div')
  el.className = 'device-marker'
  el.style.cssText = `
    width: 32px;
    height: 32px;
    background: ${getMarkerColor(device.status)};
    border: 2px solid #fff;
    border-radius: 50%;
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 2px 8px rgba(0,0,0,0.3);
    transition: transform 0.2s;
  `
  el.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="#fff"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/></svg>'
  
  el.addEventListener('mouseenter', () => {
    el.style.transform = 'scale(1.2)'
  })
  el.addEventListener('mouseleave', () => {
    el.style.transform = 'scale(1)'
  })

  return el
}

function clearMarkers() {
  markers.forEach(marker => marker.remove())
  markers.length = 0
}

function addMarkers() {
  clearMarkers()
  
  const devicesWithLocation = devices.value.filter(d => d.location?.lat && d.location?.lng)
  
  devicesWithLocation.forEach(dev => {
    if (!map) return
    
    const el = createMarkerElement(dev)
    const marker = new maplibregl.Marker({ element: el })
      .setLngLat([dev.location!.lng, dev.location!.lat])
      .addTo(map)
    
    el.addEventListener('click', () => {
      selectedDevice.value = dev
      drawerVisible.value = true
      loadDeviceTelemetry(dev.id)
    })

    markers.push(marker)
  })
}

async function loadDevices() {
  try {
    const res = await device.getList({ page: 1, pageSize: 500, status: filterStatus.value || undefined })
    devices.value = res.data.list
    addMarkers()
  } catch (error) {
    console.error('Failed to load devices:', error)
  }
}

async function loadDeviceTelemetry(deviceId: string) {
  try {
    const res = await device.getTelemetry(deviceId, {})
    if (res.data.length > 0) {
      latestTelemetry.value = res.data[res.data.length - 1].metrics
    }
  } catch (error) {
    console.error('Failed to load telemetry:', error)
  }
}

function fitBounds() {
  if (!map || markers.length === 0) return
  
  const devicesWithLocation = devices.value.filter(d => d.location?.lat && d.location?.lng)
  if (devicesWithLocation.length === 0) return

  const bounds = new maplibregl.LngLatBounds()
  devicesWithLocation.forEach(dev => {
    bounds.extend([dev.location!.lng, dev.location!.lat])
  })

  map.fitBounds(bounds, { padding: 50 })
}

function goToDevice() {
  if (selectedDevice.value) {
    router.push(`/devices/${selectedDevice.value.id}`)
  }
}

onMounted(() => {
  if (!mapContainer.value) return

  map = new maplibregl.Map({
    container: mapContainer.value,
    style: import.meta.env.VITE_MAP_TILE_URL || 'https://tiles.stadiamaps.com/styles/alidade_smooth.json',
    center: [116.4, 39.9],
    zoom: 4
  })

  map.addControl(new maplibregl.NavigationControl())

  map.on('load', () => {
    loadDevices()
  })
})

onUnmounted(() => {
  clearMarkers()
  map?.remove()
})
</script>

<style scoped lang="scss">
.map-monitor {
  height: calc(100vh - 120px);
  display: flex;
  flex-direction: column;

  .map-controls {
    display: flex;
    gap: 12px;
  }
}

.map-container {
  flex: 1;
  border-radius: 4px;
  overflow: hidden;
}

.device-drawer {
  h4 {
    margin-bottom: 12px;
    color: #303133;
  }

  .telemetry-info {
    .telemetry-item {
      display: flex;
      justify-content: space-between;
      padding: 8px 12px;
      background: #f5f7fa;
      border-radius: 4px;
      margin-bottom: 8px;

      .telemetry-label {
        color: #909399;
        font-size: 13px;
      }

      .telemetry-value {
        color: #303133;
        font-weight: 600;
      }
    }
  }
}

:deep(.device-marker:hover) {
  z-index: 10;
}
</style>
