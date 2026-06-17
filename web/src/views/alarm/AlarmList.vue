<template>
  <div class="alarm-list">
    <div class="page-header">
      <h2 class="page-title">告警列表</h2>
    </div>

    <div class="page-container">
      <div class="filter-bar">
        <el-select v-model="filterStatus" placeholder="告警状态" clearable style="width: 120px" @change="loadData">
          <el-option label="活跃" value="active" />
          <el-option label="已确认" value="acknowledged" />
          <el-option label="已解决" value="resolved" />
        </el-select>

        <el-select v-model="filterLevel" placeholder="告警级别" clearable style="width: 120px" @change="loadData">
          <el-option label="严重" value="critical" />
          <el-option label="重要" value="major" />
          <el-option label="一般" value="minor" />
          <el-option label="提示" value="info" />
        </el-select>
      </div>

      <el-table :data="alarms" v-loading="loading" stripe>
        <el-table-column prop="deviceName" label="设备名称" min-width="150" />
        <el-table-column prop="type" label="告警类型" min-width="120" />
        <el-table-column prop="level" label="级别" width="100">
          <template #default="{ row }">
            <alarm-level :level="row.level" />
          </template>
        </el-table-column>
        <el-table-column prop="message" label="告警消息" min-width="200" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <status-badge :status="row.status" type="alarm" />
          </template>
        </el-table-column>
        <el-table-column prop="triggerTime" label="触发时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.triggerTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button
              v-if="row.status === 'active'"
              type="primary"
              link
              @click="handleAcknowledge(row)"
            >
              确认
            </el-button>
            <el-button
              v-if="row.status === 'acknowledged'"
              type="success"
              link
              @click="handleResolve(row)"
            >
              处理
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <pagination
        v-model:page="page"
        v-model:page-size="pageSize"
        :total="total"
        @change="loadData"
      />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import AlarmLevel from '@/components/alarm/AlarmLevel.vue'
import StatusBadge from '@/components/common/StatusBadge.vue'
import Pagination from '@/components/common/Pagination.vue'
import { alarm } from '@/api'
import { formatDate } from '@/utils/format'
import type { Alarm } from '@/types'

const loading = ref(false)
const alarms = ref<Alarm[]>([])

const page = ref(1)
const pageSize = ref(10)
const total = ref(0)
const filterStatus = ref('')
const filterLevel = ref('')

async function loadData() {
  loading.value = true
  try {
    const res = await alarm.getList({
      page: page.value,
      pageSize: pageSize.value,
      status: filterStatus.value || undefined,
      level: filterLevel.value || undefined
    })
    alarms.value = res.data.list
    total.value = res.data.total
  } catch (error) {
    ElMessage.error('加载告警列表失败')
  } finally {
    loading.value = false
  }
}

async function handleAcknowledge(row: any) {
  await ElMessageBox.prompt('请输入备注（可选）', '确认告警', {
    confirmButtonText: '确定',
    cancelButtonText: '取消'
  })
  try {
    await alarm.acknowledge(row.id)
    ElMessage.success('已确认')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

async function handleResolve(row: any) {
  const { value } = await ElMessageBox.prompt('请输入处理备注', '处理告警', {
    confirmButtonText: '确定',
    cancelButtonText: '取消'
  })
  try {
    await alarm.resolve(row.id, value || '')
    ElMessage.success('已处理')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

onMounted(loadData)
</script>
