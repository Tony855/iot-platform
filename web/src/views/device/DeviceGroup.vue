<template>
  <div class="device-group">
    <div class="page-header">
      <h2 class="page-title">设备分组</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        新增分组
      </el-button>
    </div>

    <div class="page-container">
      <el-row :gutter="20">
        <el-col :span="8">
          <div class="group-tree">
            <el-tree
              ref="treeRef"
              :data="groups"
              :props="{ label: 'name', children: 'children' }"
              node-key="id"
              default-expand-all
              @node-click="handleNodeClick"
            >
              <template #default="{ node, data }">
                <span class="tree-node">
                  <span>{{ node.label }}</span>
                  <span class="node-actions">
                    <el-icon @click.stop="handleEdit(data)"><Edit /></el-icon>
                    <el-icon @click.stop="handleDelete(data)"><Delete /></el-icon>
                  </span>
                </span>
              </template>
            </el-tree>
          </div>
        </el-col>

        <el-col :span="16">
          <div class="group-devices" v-if="selectedGroup">
            <h3 class="section-title">{{ selectedGroup.name }} - 设备列表</h3>
            <el-table :data="groupDevices" v-loading="loadingDevices" stripe>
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
              <el-table-column label="操作" width="100">
                <template #default="{ row }">
                  <el-button type="primary" link @click="goToDevice(row as any)">详情</el-button>
                </template>
              </el-table-column>
            </el-table>
          </div>
          <el-empty v-else description="请选择一个分组" />
        </el-col>
      </el-row>
    </div>

    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑分组' : '新增分组'"
      width="400px"
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="分组名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入分组名称" />
        </el-form-item>
        <el-form-item label="上级分组">
          <el-tree-select
            v-model="form.parentId"
            :data="groupOptions"
            :props="{ label: 'name', value: 'id' } as any"
            placeholder="请选择上级分组"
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
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import StatusBadge from '@/components/common/StatusBadge.vue'
import { device } from '@/api'
import type { DeviceGroup, Device } from '@/types'

const router = useRouter()

const loadingDevices = ref(false)
const groups = ref<DeviceGroup[]>([])
const groupDevices = ref<Device[]>([])
const selectedGroup = ref<DeviceGroup | null>(null)
const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)

const formRef = ref<FormInstance>()
const form = reactive<Partial<DeviceGroup>>({
  name: '',
  parentId: ''
})

const rules: FormRules = {
  name: [{ required: true, message: '请输入分组名称', trigger: 'blur' }]
}

const groupOptions = computed(() => groups.value)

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

async function loadGroups() {
  try {
    const res = await device.getGroups()
    groups.value = res.data
  } catch (error) {
    ElMessage.error('加载分组列表失败')
  }
}

async function loadGroupDevices(groupId: string) {
  loadingDevices.value = true
  try {
    const res = await device.getList({ page: 1, pageSize: 100, groupId })
    groupDevices.value = res.data.list
  } catch (error) {
    ElMessage.error('加载设备列表失败')
  } finally {
    loadingDevices.value = false
  }
}

function handleNodeClick(data: DeviceGroup) {
  selectedGroup.value = data
  loadGroupDevices(data.id)
}

function handleCreate() {
  isEdit.value = false
  Object.assign(form, { name: '', parentId: '' })
  dialogVisible.value = true
}

function handleEdit(data: DeviceGroup) {
  isEdit.value = true
  Object.assign(form, { id: data.id, name: data.name, parentId: data.parentId })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      if (isEdit.value && form.id) {
        await device.updateGroup(form.id, form)
        ElMessage.success('更新成功')
      } else {
        await device.createGroup(form)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadGroups()
    } catch (error) {
      ElMessage.error('操作失败')
    } finally {
      submitting.value = false
    }
  })
}

async function handleDelete(data: DeviceGroup) {
  await ElMessageBox.confirm('确定要删除该分组吗？', '警告', { type: 'warning' })
  try {
    await device.deleteGroup(data.id)
    ElMessage.success('删除成功')
    if (selectedGroup.value?.id === data.id) {
      selectedGroup.value = null
      groupDevices.value = []
    }
    loadGroups()
  } catch {
    ElMessage.error('删除失败')
  }
}

function goToDevice(row: Device) {
  router.push(`/devices/${row.id}`)
}

onMounted(loadGroups)
</script>

<style scoped lang="scss">
.device-group {
  .tree-node {
    display: flex;
    justify-content: space-between;
    align-items: center;
    width: 100%;
    padding-right: 8px;

    .node-actions {
      display: none;
      gap: 4px;

      .el-icon {
        cursor: pointer;
        color: #909399;

        &:hover {
          color: #409EFF;
        }
      }
    }
  }

  .el-tree-node__content:hover .node-actions {
    display: flex;
  }

  .group-devices {
    .section-title {
      font-size: 16px;
      font-weight: 600;
      color: #303133;
      margin-bottom: 16px;
    }
  }
}
</style>
