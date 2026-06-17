<template>
  <div class="firmware-list">
    <div class="page-header">
      <h2 class="page-title">固件列表</h2>
      <el-button type="primary" @click="handleUpload">
        <el-icon><Upload /></el-icon>
        上传固件
      </el-button>
    </div>

    <div class="page-container">
      <div class="filter-bar">
        <el-select v-model="filterType" placeholder="设备类型" clearable style="width: 120px" @change="loadData">
          <el-option label="网关" value="gateway" />
          <el-option label="传感器" value="sensor" />
          <el-option label="执行器" value="actuator" />
          <el-option label="控制器" value="controller" />
          <el-option label="其他" value="other" />
        </el-select>
      </div>

      <el-table :data="firmwares" v-loading="loading" stripe>
        <el-table-column prop="name" label="固件名称" min-width="150" />
        <el-table-column prop="version" label="版本号" width="120" />
        <el-table-column prop="deviceType" label="适用设备" width="100">
          <template #default="{ row }">
            {{ getDeviceTypeLabel(row.deviceType) }}
          </template>
        </el-table-column>
        <el-table-column prop="fileSize" label="文件大小" width="120">
          <template #default="{ row }">
            {{ formatFileSize(row.fileSize) }}
          </template>
        </el-table-column>
        <el-table-column prop="checksum" label="校验码" min-width="150" show-overflow-tooltip />
        <el-table-column prop="createTime" label="上传时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" fixed="right">
          <template #default="{ row }">
            <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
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

    <el-dialog v-model="uploadDialogVisible" title="上传固件" width="400px">
      <el-form ref="uploadFormRef" :model="uploadForm" :rules="uploadRules" label-width="100px">
        <el-form-item label="固件名称" prop="name">
          <el-input v-model="uploadForm.name" placeholder="请输入固件名称" />
        </el-form-item>
        <el-form-item label="版本号" prop="version">
          <el-input v-model="uploadForm.version" placeholder="例如: 1.0.0" />
        </el-form-item>
        <el-form-item label="适用设备" prop="deviceType">
          <el-select v-model="uploadForm.deviceType" placeholder="请选择设备类型" style="width: 100%">
            <el-option label="网关" value="gateway" />
            <el-option label="传感器" value="sensor" />
            <el-option label="执行器" value="actuator" />
            <el-option label="控制器" value="controller" />
            <el-option label="其他" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="固件文件" prop="file">
          <el-upload
            ref="uploadRef"
            :auto-upload="false"
            :limit="1"
            :on-change="handleFileChange"
          >
            <template #trigger>
              <el-button>选择文件</el-button>
            </template>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="uploadDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitUpload" :loading="uploading">上传</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import Pagination from '@/components/common/Pagination.vue'
import { ota } from '@/api'
import { formatDate, formatFileSize } from '@/utils/format'
import type { Firmware } from '@/types'

const loading = ref(false)
const firmwares = ref<Firmware[]>([])
const uploadDialogVisible = ref(false)
const uploading = ref(false)

const page = ref(1)
const pageSize = ref(10)
const total = ref(0)
const filterType = ref('')

const uploadFormRef = ref<FormInstance>()
const uploadForm = reactive({
  name: '',
  version: '',
  deviceType: '',
  file: null as File | null
})

const uploadRules: FormRules = {
  name: [{ required: true, message: '请输入固件名称', trigger: 'blur' }],
  version: [{ required: true, message: '请输入版本号', trigger: 'blur' }],
  deviceType: [{ required: true, message: '请选择设备类型', trigger: 'change' }]
}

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
    const res = await ota.getFirmwares({
      page: page.value,
      pageSize: pageSize.value,
      deviceType: filterType.value || undefined
    })
    firmwares.value = res.data.list
    total.value = res.data.total
  } catch (error) {
    ElMessage.error('加载固件列表失败')
  } finally {
    loading.value = false
  }
}

function handleUpload() {
  Object.assign(uploadForm, { name: '', version: '', deviceType: '', file: null })
  uploadDialogVisible.value = true
}

function handleFileChange(file: unknown) {
  uploadForm.file = (file as { raw: File }).raw
}

async function handleSubmitUpload() {
  if (!uploadFormRef.value) return
  await uploadFormRef.value.validate(async (valid) => {
    if (!valid) return
    if (!uploadForm.file) {
      ElMessage.warning('请选择固件文件')
      return
    }

    uploading.value = true
    try {
      const formData = new FormData()
      formData.append('file', uploadForm.file)
      formData.append('name', uploadForm.name)
      formData.append('version', uploadForm.version)
      formData.append('deviceType', uploadForm.deviceType)

      await ota.uploadFirmware(formData)
      ElMessage.success('上传成功')
      uploadDialogVisible.value = false
      loadData()
    } catch {
      ElMessage.error('上传失败')
    } finally {
      uploading.value = false
    }
  })
}

async function handleDelete(row: any) {
  await ElMessageBox.confirm('确定要删除该固件吗？', '警告', { type: 'warning' })
  try {
    await ota.deleteFirmware(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch {
    ElMessage.error('删除失败')
  }
}

onMounted(loadData)
</script>
