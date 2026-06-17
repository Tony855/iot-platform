<template>
  <div class="dashboard">
    <div class="page-header">
      <h2 class="page-title">仪表盘</h2>
    </div>

    <el-row :gutter="20" class="stats-row">
      <el-col :span="6">
        <stat-card
          title="设备总数"
          :value="stats.totalDevices"
          icon="Connection"
          color="#409EFF"
        >
          <template #footer>
            <span>在线 {{ stats.onlineDevices }}</span>
          </template>
        </stat-card>
      </el-col>
      <el-col :span="6">
        <stat-card
          title="在线设备"
          :value="stats.onlineDevices"
          icon="CircleCheck"
          color="#67C23A"
        />
      </el-col>
      <el-col :span="6">
        <stat-card
          title="离线设备"
          :value="stats.offlineDevices"
          icon="CircleClose"
          color="#909399"
        />
      </el-col>
      <el-col :span="6">
        <stat-card
          title="告警设备"
          :value="stats.warningDevices"
          icon="WarningFilled"
          color="#E6A23C"
        />
      </el-col>
    </el-row>

    <el-row :gutter="20" class="charts-row">
      <el-col :span="12">
        <div class="page-container">
          <h3 class="chart-title">设备类型分布</h3>
          <data-chart :option="deviceTypeChartOption" height="300px" />
        </div>
      </el-col>
      <el-col :span="12">
        <div class="page-container">
          <h3 class="chart-title">告警趋势</h3>
          <data-chart :option="alarmTrendChartOption" height="300px" />
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="mt-20">
      <el-col :span="16">
        <div class="page-container">
          <h3 class="chart-title">最近告警</h3>
          <div class="recent-alarms">
            <alarm-item
              v-for="alarm in recentAlarms"
              :key="alarm.id"
              :alarm="alarm"
              @acknowledge="handleAcknowledge"
              @resolve="handleResolve"
            />
            <el-empty v-if="!recentAlarms.length" description="暂无告警" />
          </div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="page-container">
          <h3 class="chart-title">快捷操作</h3>
          <div class="quick-actions">
            <el-button type="primary" plain @click="$router.push('/devices')">
              <el-icon><Connection /></el-icon>
              设备管理
            </el-button>
            <el-button type="warning" plain @click="$router.push('/alarms')">
              <el-icon><Bell /></el-icon>
              告警列表
            </el-button>
            <el-button type="success" plain @click="$router.push('/firmwares')">
              <el-icon><Upload /></el-icon>
              固件管理
            </el-button>
            <el-button type="info" plain @click="$router.push('/map')">
              <el-icon><MapLocation /></el-icon>
              地图监控
            </el-button>
          </div>
        </div>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import * as echarts from 'echarts'
import StatCard from '@/components/common/StatCard.vue'
import DataChart from '@/components/common/DataChart.vue'
import AlarmItem from '@/components/alarm/AlarmItem.vue'
import { dashboardApi, alarmApi } from '@/api'
import type { DashboardStats, DeviceTypeDistribution, AlarmTrend, Alarm } from '@/types'
import { ElMessage } from 'element-plus'

const stats = ref<DashboardStats>({
  totalDevices: 0,
  onlineDevices: 0,
  offlineDevices: 0,
  warningDevices: 0,
  todayAlarms: 0,
  criticalAlarms: 0
})

const deviceTypeDist = ref<DeviceTypeDistribution[]>([])
const alarmTrend = ref<AlarmTrend[]>([])
const recentAlarms = ref<Alarm[]>([])

const deviceTypeChartOption = computed<echarts.EChartsOption>(() => ({
  tooltip: { trigger: 'item' },
  legend: { bottom: 0 },
  series: [{
    type: 'pie',
    radius: ['40%', '70%'],
    avoidLabelOverlap: false,
    itemStyle: { borderRadius: 10, borderColor: '#fff', borderWidth: 2 },
    label: { show: false },
    emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
    data: deviceTypeDist.value.map(item => ({
      name: getDeviceTypeLabel(item.type),
      value: item.count
    }))
  }]
}))

const alarmTrendChartOption = computed<echarts.EChartsOption>(() => ({
  tooltip: { trigger: 'axis' },
  legend: { data: ['告警数', '严重告警'], bottom: 0 },
  grid: { left: '3%', right: '4%', bottom: '15%', top: '3%', containLabel: true },
  xAxis: {
    type: 'category',
    boundaryGap: false,
    data: alarmTrend.value.map(item => item.date)
  },
  yAxis: { type: 'value' },
  series: [
    {
      name: '告警数',
      type: 'line',
      smooth: true,
      data: alarmTrend.value.map(item => item.count),
      areaStyle: { opacity: 0.3 }
    },
    {
      name: '严重告警',
      type: 'line',
      smooth: true,
      data: alarmTrend.value.map(item => item.criticalCount),
      areaStyle: { opacity: 0.3 }
    }
  ]
}))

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

async function loadData() {
  try {
    const [statsRes, typeRes, trendRes, alarmsRes] = await Promise.all([
      dashboardApi.getStats(),
      dashboardApi.getDeviceTypeDistribution(),
      dashboardApi.getAlarmTrend({ days: 7 }),
      dashboardApi.getRecentAlarms({ limit: 5 })
    ])
    stats.value = statsRes.data
    deviceTypeDist.value = typeRes.data
    alarmTrend.value = trendRes.data
    recentAlarms.value = alarmsRes.data
  } catch (error) {
    console.error('Failed to load dashboard data:', error)
  }
}

async function handleAcknowledge(alarm: Alarm) {
  try {
    await alarmApi.acknowledge(alarm.id)
    ElMessage.success('已确认告警')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

async function handleResolve(alarm: Alarm) {
  try {
    await alarmApi.resolve(alarm.id, '已处理')
    ElMessage.success('已处理告警')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

onMounted(loadData)
</script>

<style scoped lang="scss">
.dashboard {
  .stats-row {
    margin-bottom: 20px;
  }

  .charts-row {
    margin-bottom: 0;
  }

  .chart-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 16px;
  }

  .recent-alarms {
    max-height: 400px;
    overflow-y: auto;
  }

  .quick-actions {
    display: flex;
    flex-direction: column;
    gap: 12px;

    .el-button {
      width: 100%;
      justify-content: flex-start;
    }
  }
}
</style>
