<template>
  <div class="device-list">
    <div class="page-header">
      <h2 class="page-title">设备列表</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        新增设备
      </el-button>
    </div>

    <div class="page-container">
      <div class="filter-bar">
        <el-input
          v-model="keyword"
          placeholder="搜索设备名称/序列号"
          style="width: 240px"
          clearable
          @clear="loadData"
          @keyup.enter="loadData"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>

        <el-select v-model="filterStatus" placeholder="设备状态" clearable style="width: 120px" @change="loadData">
          <el-option label="在线" value="online" />
          <el-option label="离线" value="offline" />
          <el-option label="告警" value="warning" />
          <el-option label="故障" value="fault" />
        </el-select>

        <el-select v-model="filterType" placeholder="设备类型" clearable style="width: 120px" @change="loadData">
          <el-option label="网关" value="gateway" />
          <el-option label="传感器" value="sensor" />
          <el-option label="执行器" value="actuator" />
          <el-option label="控制器" value="controller" />
          <el-option label="摄像头" value="camera" />
          <el-option label="其他" value="other" />
        </el-select>
      </div>

      <el-table :data="devices" v-loading="loading" stripe>
        <el-table-column prop="name" label="设备名称" min-width="150" />
        <el-table-column prop="serialNumber" label="序列号" min-width="150" />
        <el-table-column prop="type" label="设备类型" width="100">
          <template #default="{ row }">
            {{ getDeviceTypeLabel(row.type) }}
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <status-badge :status="row.status" type="device" />
          </template>
        </el-table-column>
        <el-table-column prop="lastOnlineTime" label="最后在线" width="180">
          <template #default="{ row }">
            {{ row.lastOnlineTime ? formatDate(row.lastOnlineTime) : '-' }}
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="handleDetail(row as any)">详情</el-button>
            <el-button type="primary" link @click="handleEdit(row as any)">编辑</el-button>
            <el-button type="danger" link @click="handleDelete(row as any)">删除</el-button>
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

    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑设备' : '新增设备'"
      width="500px"
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="设备名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入设备名称" />
        </el-form-item>
        <el-form-item label="序列号" prop="serialNumber">
          <el-input v-model="form.serialNumber" placeholder="请输入序列号" :disabled="isEdit" />
        </el-form-item>
        <el-form-item label="设备类型" prop="type">
          <el-select v-model="form.type" placeholder="请选择设备类型" style="width: 100%">
            <el-option label="网关" value="gateway" />
            <el-option label="传感器" value="sensor" />
            <el-option label="执行器" value="actuator" />
            <el-option label="控制器" value="controller" />
            <el-option label="摄像头" value="camera" />
            <el-option label="其他" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="设备分组" prop="groupId">
          <el-tree-select
            v-model="form.groupId"
            :data="groupOptions"
            :props="{ label: 'name', value: 'id' } as any"
            placeholder="请选择设备分组"
            clearable
            check-strictly
            style="width: 100%"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import StatusBadge from '@/components/common/StatusBadge.vue'
import Pagination from '@/components/common/Pagination.vue'
import { device } from '@/api'
import { formatDate } from '@/utils/format'
import type { Device, DeviceGroup } from '@/types'

const router = useRouter()

const loading = ref(false)
const devices = ref<Device[]>([])
const groups = ref<DeviceGroup[]>([])
const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)

const page = ref(1)
const pageSize = ref(10)
const total = ref(0)
const keyword = ref('')
const filterStatus = ref('')
const filterType = ref('')

const formRef = ref<FormInstance>()
const form = reactive<Partial<Device>>({
  name: '',
  serialNumber: '',
  type: 'sensor',
  groupId: ''
})

const rules: FormRules = {
  name: [{ required: true, message: '请输入设备名称', trigger: 'blur' }],
  serialNumber: [{ required: true, message: '请输入序列号', trigger: 'blur' }],
  type: [{ required: true, message: '请选择设备类型', trigger: 'change' }]
}

const groupOptions = ref<DeviceGroup[]>([])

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
  loading.value = true
  try {
    const res = await device.getList({
      page: page.value,
      pageSize: pageSize.value,
      keyword: keyword.value || undefined,
      status: filterStatus.value || undefined,
      type: filterType.value || undefined
    })
    devices.value = res.data.list
    total.value = res.data.total
  } catch (error) {
    ElMessage.error('加载设备列表失败')
  } finally {
    loading.value = false
  }
}

async function loadGroups() {
  try {
    const res = await device.getGroups()
    groups.value = res.data
    groupOptions.value = res.data
  } catch (error) {
    console.error('Failed to load groups:', error)
  }
}

function handleCreate() {
  isEdit.value = false
  Object.assign(form, { name: '', serialNumber: '', type: 'sensor', groupId: '' })
  dialogVisible.value = true
}

function handleEdit(row: Device) {
  isEdit.value = true
  Object.assign(form, { id: row.id, name: row.name, serialNumber: row.serialNumber, type: row.type, groupId: row.groupId })
  dialogVisible.value = true
}

function handleDetail(row: Device) {
  router.push(`/devices/${row.id}`)
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      if (isEdit.value && form.id) {
        await device.update(form.id, form)
        ElMessage.success('更新成功')
      } else {
        await device.create(form)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadData()
    } catch (error) {
      ElMessage.error('操作失败')
    } finally {
      submitting.value = false
    }
  })
}

async function handleDelete(row: Device) {
  await ElMessageBox.confirm('确定要删除该设备吗？', '警告', { type: 'warning' })
  try {
    await device.delete(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch {
    ElMessage.error('删除失败')
  }
}

onMounted(() => {
  loadData()
  loadGroups()
})
</script>
