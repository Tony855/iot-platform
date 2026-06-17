<template>
  <div class="tenant-list">
    <div class="page-header">
      <h2 class="page-title">租户管理</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        新增租户
      </el-button>
    </div>

    <div class="page-container">
      <el-table :data="tenants" v-loading="loading" stripe>
        <el-table-column prop="name" label="租户名称" min-width="150" />
        <el-table-column prop="code" label="租户代码" min-width="120" />
        <el-table-column prop="contactEmail" label="联系人邮箱" min-width="180" />
        <el-table-column prop="contactPhone" label="联系人电话" min-width="120" />
        <el-table-column prop="deviceLimit" label="设备限额" width="100">
          <template #default="{ row }">
            {{ row.deviceCount }} / {{ row.deviceLimit }}
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'" size="small">
              {{ row.status === 'active' ? '正常' : '停用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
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
      :title="isEdit ? '编辑租户' : '新增租户'"
      width="500px"
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="租户名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入租户名称" />
        </el-form-item>
        <el-form-item label="租户代码" prop="code">
          <el-input v-model="form.code" placeholder="请输入租户代码" :disabled="isEdit" />
        </el-form-item>
        <el-form-item label="联系人邮箱" prop="contactEmail">
          <el-input v-model="form.contactEmail" placeholder="请输入联系人邮箱" />
        </el-form-item>
        <el-form-item label="联系人电话">
          <el-input v-model="form.contactPhone" placeholder="请输入联系人电话" />
        </el-form-item>
        <el-form-item label="设备限额" prop="deviceLimit">
          <el-input-number v-model="form.deviceLimit" :min="1" :max="100000" style="width: 100%" />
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
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import Pagination from '@/components/common/Pagination.vue'
import { tenant } from '@/api'
import { formatDate } from '@/utils/format'
import type { Tenant } from '@/types'

const loading = ref(false)
const tenants = ref<Tenant[]>([])
const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)

const page = ref(1)
const pageSize = ref(10)
const total = ref(0)

const formRef = ref<FormInstance>()
const form = reactive<Partial<Tenant>>({
  name: '',
  code: '',
  contactEmail: '',
  contactPhone: '',
  deviceLimit: 100
})

const rules: FormRules = {
  name: [{ required: true, message: '请输入租户名称', trigger: 'blur' }],
  code: [{ required: true, message: '请输入租户代码', trigger: 'blur' }],
  contactEmail: [
    { required: true, message: '请输入联系人邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }
  ],
  deviceLimit: [{ required: true, message: '请输入设备限额', trigger: 'blur' }]
}

async function loadData() {
  loading.value = true
  try {
    const res = await tenant.getList({ page: page.value, pageSize: pageSize.value })
    tenants.value = res.data.list
    total.value = res.data.total
  } catch (error) {
    ElMessage.error('加载租户列表失败')
  } finally {
    loading.value = false
  }
}

function handleCreate() {
  isEdit.value = false
  Object.assign(form, { name: '', code: '', contactEmail: '', contactPhone: '', deviceLimit: 100 })
  dialogVisible.value = true
}

function handleEdit(row: any) {
  isEdit.value = true
  Object.assign(form, { id: row.id, name: row.name, code: row.code, contactEmail: row.contactEmail, contactPhone: row.contactPhone, deviceLimit: row.deviceLimit })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      if (isEdit.value && form.id) {
        await tenant.update(form.id, form)
        ElMessage.success('更新成功')
      } else {
        await tenant.create(form)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadData()
    } catch {
      ElMessage.error('操作失败')
    } finally {
      submitting.value = false
    }
  })
}

async function handleDelete(row: any) {
  await ElMessageBox.confirm('确定要删除该租户吗？', '警告', { type: 'warning' })
  try {
    await tenant.delete(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch {
    ElMessage.error('删除失败')
  }
}

onMounted(loadData)
</script>
