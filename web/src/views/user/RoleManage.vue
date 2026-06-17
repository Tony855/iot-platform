<template>
  <div class="role-manage">
    <div class="page-header">
      <h2 class="page-title">角色管理</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        新增角色
      </el-button>
    </div>

    <div class="page-container">
      <el-table :data="roles" v-loading="loading" stripe>
        <el-table-column prop="name" label="角色名称" min-width="150" />
        <el-table-column prop="code" label="角色代码" min-width="120" />
        <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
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
    </div>

    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑角色' : '新增角色'"
      width="600px"
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="角色名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入角色名称" />
        </el-form-item>
        <el-form-item label="角色代码" prop="code">
          <el-input v-model="form.code" placeholder="请输入角色代码" :disabled="isEdit" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入描述" />
        </el-form-item>
        <el-form-item label="权限配置">
          <el-tree
            ref="treeRef"
            :data="permissionTree"
            :props="{ label: 'name', children: 'children' }"
            node-key="id"
            show-checkbox
            default-expand-all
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
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { roleApi } from '@/api'
import { formatDate } from '@/utils/format'
import type { Role, Permission } from '@/types'

const loading = ref(false)
const roles = ref<Role[]>([])
const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)

const permissionTree = ref<Permission[]>([
  {
    id: '1',
    name: '设备管理',
    code: 'device',
    type: 'menu',
    children: [
      { id: '1-1', name: '查看设备', code: 'device:view', type: 'button', parentId: '1' },
      { id: '1-2', name: '管理设备', code: 'device:manage', type: 'button', parentId: '1' }
    ]
  },
  {
    id: '2',
    name: '告警管理',
    code: 'alarm',
    type: 'menu',
    children: [
      { id: '2-1', name: '查看告警', code: 'alarm:view', type: 'button', parentId: '2' },
      { id: '2-2', name: '处理告警', code: 'alarm:handle', type: 'button', parentId: '2' }
    ]
  },
  {
    id: '3',
    name: '系统管理',
    code: 'system',
    type: 'menu',
    children: [
      { id: '3-1', name: '用户管理', code: 'user:manage', type: 'button', parentId: '3' },
      { id: '3-2', name: '角色管理', code: 'role:manage', type: 'button', parentId: '3' }
    ]
  }
])

const formRef = ref<FormInstance>()
const treeRef = ref()
const form = reactive<Partial<Role>>({
  name: '',
  code: '',
  description: '',
  permissions: []
})

const rules: FormRules = {
  name: [{ required: true, message: '请输入角色名称', trigger: 'blur' }],
  code: [{ required: true, message: '请输入角色代码', trigger: 'blur' }]
}

async function loadData() {
  loading.value = true
  try {
    const res = await roleApi.list()
    roles.value = res.data
  } catch (error) {
    ElMessage.error('加载角色列表失败')
  } finally {
    loading.value = false
  }
}

function handleCreate() {
  isEdit.value = false
  Object.assign(form, { name: '', code: '', description: '', permissions: [] })
  dialogVisible.value = true
}

function handleEdit(row: any) {
  isEdit.value = true
  Object.assign(form, { id: row.id, name: row.name, code: row.code, description: row.description, permissions: [...row.permissions] })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      const checkedKeys = treeRef.value?.getCheckedKeys() || []
      const permissions = [...checkedKeys]
      
      if (isEdit.value && form.id) {
        await roleApi.update(form.id, { ...form, permissions })
        ElMessage.success('更新成功')
      } else {
        await roleApi.create({ ...form, permissions })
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
  await ElMessageBox.confirm('确定要删除该角色吗？', '警告', { type: 'warning' })
  try {
    await roleApi.delete(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch {
    ElMessage.error('删除失败')
  }
}

onMounted(loadData)
</script>
