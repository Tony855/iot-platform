<template>
  <div ref="chartRef" class="telemetry-chart"></div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch } from 'vue'
import * as echarts from 'echarts'
import type { TelemetryData } from '@/types'

interface Props {
  data: TelemetryData[]
  metric?: string
  height?: string
}

const props = withDefaults(defineProps<Props>(), {
  height: '300px'
})

const chartRef = ref<HTMLDivElement>()
let chartInstance: echarts.ECharts | null = null

function initChart() {
  if (!chartRef.value) return
  chartInstance = echarts.init(chartRef.value)
  updateChart()
}

function updateChart() {
  if (!chartInstance || !props.data.length) return

  const timestamps = props.data.map(d => new Date(d.timestamp).toLocaleString())
  const metrics = props.metric 
    ? [props.metric] 
    : Object.keys(props.data[0]?.metrics || {})

  const series: echarts.SeriesOption[] = metrics.map(metric => ({
    name: metric,
    type: 'line' as const,
    smooth: true,
    data: props.data.map(d => d.metrics[metric] ?? null),
    connectNulls: true
  }))

  const option: echarts.EChartsOption = {
    tooltip: {
      trigger: 'axis',
      formatter: (params: unknown) => {
        const p = params as { axisValue: string; seriesName: string; value: number }[]
        return `${p[0].axisValue}<br/>` + 
          p.map(item => `${item.seriesName}: ${item.value}`).join('<br/>')
      }
    },
    legend: {
      data: metrics,
      bottom: 0
    },
    grid: {
      left: '3%',
      right: '4%',
      bottom: '15%',
      top: '3%',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      boundaryGap: false,
      data: timestamps
    },
    yAxis: {
      type: 'value'
    },
    series
  }

  chartInstance.setOption(option)
}

watch(() => props.data, updateChart, { deep: true })

onMounted(() => {
  initChart()
  window.addEventListener('resize', () => chartInstance?.resize())
})

onUnmounted(() => {
  window.removeEventListener('resize', () => chartInstance?.resize())
  chartInstance?.dispose()
})
</script>

<style scoped lang="scss">
.telemetry-chart {
  width: 100%;
  height: v-bind(height);
}
</style>
