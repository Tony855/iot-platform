<template>
  <div class="alarm-rule">
    <div class="page-header">
      <h2 class="page-title">告警规则</h2>
      <el-button type="primary" @click="handleCreate">
        <el-icon><Plus /></el-icon>
        新增规则
      </el-button>
    </div>

    <div class="page-container">
      <el-table :data="alarmRules" v-loading="loading" stripe>
        <el-table-column prop="name" label="规则名称" min-width="150" />
        <el-table-column prop="condition" label="触发条件" min-width="200" show-overflow-tooltip />
        <el-table-column prop="level" label="告警级别" width="100">
          <template #default="{ row }">
            <alarm-level :level="row.level" />
          </template>
        </el-table-column>
        <el-table-column prop="notifyTypes" label="通知方式" width="150">
          <template #default="{ row }">
            {{ row.notifyTypes.join(', ') }}
          </template>
        </el-table-column>
        <el-table-column prop="enabled" label="状态" width="100">
          <template #default="{ row }">
            <el-switch
              :model-value="row.enabled"
              @change="handleToggle(row)"
            />
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="handleEdit(row)">编辑</el-button>
            <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑规则' : '新增规则'"
      width="500px"
    >
      <el-form ref="formRef" :model="form" :rules="formRules" label-width="100px">
        <el-form-item label="规则名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入规则名称" />
        </el-form-item>
        <el-form-item label="触发条件" prop="condition">
          <el-input
            v-model="form.condition"
            type="textarea"
            :rows="3"
            placeholder="例如: temperature > 80"
          />
        </el-form-item>
        <el-form-item label="告警级别" prop="level">
          <el-select v-model="form.level" placeholder="请选择告警级别" style="width: 100%">
            <el-option label="严重" value="critical" />
            <el-option label="重要" value="major" />
            <el-option label="一般" value="minor" />
            <el-option label="提示" value="info" />
          </el-select>
        </el-form-item>
        <el-form-item label="通知方式">
          <el-checkbox-group v-model="form.notifyTypes">
            <el-checkbox label="email">邮件</el-checkbox>
            <el-checkbox label="sms">短信</el-checkbox>
            <el-checkbox label="webhook">Webhook</el-checkbox>
          </el-checkbox-group>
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
import type { FormInstance } from 'element-plus'
import AlarmLevel from '@/components/alarm/AlarmLevel.vue'
import { alarm } from '@/api'
import { formatDate } from '@/utils/format'
import type { AlarmRule } from '@/types'

const loading = ref(false)
const alarmRules = ref<AlarmRule[]>([])
const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)

const formRef = ref<FormInstance>()
const form = reactive<Partial<AlarmRule>>({
  name: '',
  condition: '',
  level: 'major',
  notifyTypes: []
})

const formRules = {
  name: [{ required: true, message: '请输入规则名称', trigger: 'blur' }],
  condition: [{ required: true, message: '请输入触发条件', trigger: 'blur' }],
  level: [{ required: true, message: '请选择告警级别', trigger: 'change' }]
}

async function loadData() {
  loading.value = true
  try {
    const res = await alarm.getRules()
    alarmRules.value = res.data
  } catch (error) {
    ElMessage.error('加载告警规则失败')
  } finally {
    loading.value = false
  }
}

function handleCreate() {
  isEdit.value = false
  Object.assign(form, { name: '', condition: '', level: 'major', notifyTypes: [] })
  dialogVisible.value = true
}

async function handleEdit(row: any) {
  isEdit.value = true
  Object.assign(form, { id: row.id, name: row.name, condition: row.condition, level: row.level, notifyTypes: [...row.notifyTypes] })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    submitting.value = true
    try {
      if (isEdit.value && form.id) {
        await alarm.updateRule(form.id, form as AlarmRule)
        ElMessage.success('更新成功')
      } else {
        await alarm.createRule(form as AlarmRule)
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

async function handleToggle(row: any) {
  try {
    await alarm.toggleRule(row.id, !row.enabled)
    ElMessage.success(row.enabled ? '已禁用' : '已启用')
    loadData()
  } catch {
    ElMessage.error('操作失败')
  }
}

async function handleDelete(row: any) {
  await ElMessageBox.confirm('确定要删除该规则吗？', '警告', { type: 'warning' })
  try {
    await alarm.deleteRule(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch {
    ElMessage.error('删除失败')
  }
}

onMounted(loadData)
</script>
