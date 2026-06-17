<template>
  <div class="ota-task">
    <div class="page-header">
      <h2 class="page-title">升级任务</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        创建任务
      </el-button>
    </div>

    <div class="page-container">
      <div class="filter-bar">
        <el-select v-model="filterStatus" placeholder="任务状态" clearable style="width: 120px" @change="loadData">
          <el-option label="待处理" value="pending" />
          <el-option label="进行中" value="running" />
          <el-option label="已暂停" value="paused" />
          <el-option label="已完成" value="completed" />
          <el-option label="已取消" value="cancelled" />
        </el-select>
      </div>

      <el-table :data="tasks" v-loading="loading" stripe>
        <el-table-column prop="firmwareVersion" label="目标版本" width="120" />
        <el-table-column prop="targetDevices" label="目标设备数" width="100">
          <template #default="{ row }">
            {{ row.targetDevices.length }}
          </template>
        </el-table-column>
        <el-table-column prop="progress" label="进度" width="150">
          <template #default="{ row }">
            <el-progress :percentage="row.progress" :status="getProgressStatus(row)" />
          </template>
        </el-table-column>
        <el-table-column prop="successCount" label="成功/失败" width="120">
          <template #default="{ row }">
            <span class="success-count">{{ row.successCount }}</span> /
            <span class="fail-count">{{ row.failCount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <status-badge :status="row.status" type="ota" />
          </template>
        </el-table-column>
        <el-table-column prop="startTime" label="开始时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.startTime) }}
          </template>
        </el-table-column>
        <el-table-column prop="endTime" label="结束时间" width="180">
          <template #default="{ row }">
            {{ row.endTime ? formatDate(row.endTime) : '-' }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button
              v-if="row.status === 'running'"
              type="warning"
              link
              @click="handlePause(row)"
            >
              暂停
            </el-button>
            <el-button
              v-if="row.status === 'paused'"
              type="success"
              link
              @click="handleResume(row)"
            >
              恢复
            </el-button>
            <el-button
              v-if="['running', 'paused', 'pending'].includes(row.status)"
              type="danger"
              link
              @click="handleCancel(row)"
            >
              取消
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

    <el-dialog v-model="dialogVisible" title="创建升级任务" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="选择固件" prop="firmwareId">
          <el-select v-model="form.firmwareId" placeholder="请选择固件" style="width: 100%">
            <el-option
              v-for="fw in firmwares"
              :key="fw.id"
              :label="`${fw.name} (${fw.version})`"
              :value="fw.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="选择设备" prop="deviceIds">
          <el-select
            v-model="form.deviceIds"
            multiple
            placeholder="请选择设备"
            style="width: 100%"
          >
            <el-option
              v-for="dev in devices"
              :key="dev.id"
              :label="dev.name"
              :value="dev.id"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">创建</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import StatusBadge from '@/components/common/StatusBadge.vue'
import Pagination from '@/components/common/Pagination.vue'
import { ota, device as deviceApi } from '@/api'
import { formatDate } from '@/utils/format'
import type { OtaTask, Firmware, Device } from '@/types'

const loading = ref(false)
const tasks = ref<OtaTask[]>([])
const firmwares = ref<Firmware[]>([])
const devices = ref<Device[]>([])
const dialogVisible = ref(false)
const submitting = ref(false)

const page = ref(1)
const pageSize = ref(10)
const total = ref(0)
const filterStatus = ref('')

const formRef = ref<FormInstance>()
const form = reactive({
  firmwareId: '',
  deviceIds: [] as string[]
})

const rules: FormRules = {
  firmwareId: [{ required: true, message: '请选择固件', trigger: 'change' }],
  deviceIds: [{ required: true, message: '请选择设备', trigger: 'change', type: 'array', min: 1 }]
}

function getProgressStatus(task: any): '' | 'success' | 'warning' | 'exception' {
  if (task.status === 'completed') return 'success'
  if (task.status === 'cancelled') return 'exception'
  if (task.failCount > 0) return 'warning'
  return ''
}

async function loadData() {
  loading.value = true
  try {
    const res = await ota.getTasks({
      page: page.value,
      pageSize: pageSize.value,
      status: filterStatus.value || undefined
    })
    tasks.value = res.data.list
    total.value = res.data.total
  } catch (error) {
    ElMessage.error('加载升级任务失败')
  } finally {
    loading.value = false
  }
}

async function loadFirmwares() {
  try {
    const res = await ota.getFirmwares({ page: 1, pageSize: 100 })
    firmwares.value = res.data.list
  } catch (error) {
    console.error('Failed to load firmwares:', error)
  }
}

async function loadDevices() {
  try {
    const res = await deviceApi.getList({ page: 1, pageSize: 100 })
    devices.value = res.data.list
  } catch (error) {
    console.error('Failed to load devices:', error)
  }
}

function handleCreate() {
  form.firmwareId = ''
  form.deviceIds = []
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      await ota.createTask({ firmwareId: form.firmwareId, deviceIds: form.deviceIds })
      ElMessage.success('创建成功')
      dialogVisible.value = false
      loadData()
    } catch {
      ElMessage.error('创建失败')
    } finally {
      submitting.value = false
    }
  })
}

async function handlePause(row: any) {
  try {
    await ota.pauseTask(row.id)
    ElMessage.success('已暂停')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

async function handleResume(row: any) {
  try {
    await ota.resumeTask(row.id)
    ElMessage.success('已恢复')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

async function handleCancel(row: any) {
  await ElMessageBox.confirm('确定要取消该任务吗？', '警告', { type: 'warning' })
  try {
    await ota.cancelTask(row.id)
    ElMessage.success('已取消')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

onMounted(() => {
  loadData()
  loadFirmwares()
  loadDevices()
})
</script>

<style scoped lang="scss">
.success-count {
  color: #67C23A;
}

.fail-count {
  color: #F56C6C;
}
</style>
