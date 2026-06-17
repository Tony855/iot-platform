<template>
  <div class="profile">
    <div class="page-header">
      <h2 class="page-title">个人设置</h2>
    </div>

    <el-row :gutter="20">
      <el-col :span="16">
        <div class="page-container">
          <el-tabs v-model="activeTab">
            <el-tab-pane label="基本信息" name="info">
              <el-form ref="infoFormRef" :model="infoForm" :rules="infoRules" label-width="100px">
                <el-form-item label="用户名">
                  <el-input :model-value="user?.username" disabled />
                </el-form-item>
                <el-form-item label="邮箱" prop="email">
                  <el-input v-model="infoForm.email" placeholder="请输入邮箱" />
                </el-form-item>
                <el-form-item label="手机号" prop="phone">
                  <el-input v-model="infoForm.phone" placeholder="请输入手机号" />
                </el-form-item>
                <el-form-item>
                  <el-button type="primary" @click="handleUpdateProfile" :loading="savingProfile">保存</el-button>
                </el-form-item>
              </el-form>
            </el-tab-pane>

            <el-tab-pane label="修改密码" name="password">
              <el-form ref="passwordFormRef" :model="passwordForm" :rules="passwordRules" label-width="100px">
                <el-form-item label="原密码" prop="oldPassword">
                  <el-input v-model="passwordForm.oldPassword" type="password" placeholder="请输入原密码" show-password />
                </el-form-item>
                <el-form-item label="新密码" prop="newPassword">
                  <el-input v-model="passwordForm.newPassword" type="password" placeholder="请输入新密码" show-password />
                </el-form-item>
                <el-form-item label="确认密码" prop="confirmPassword">
                  <el-input v-model="passwordForm.confirmPassword" type="password" placeholder="请确认新密码" show-password />
                </el-form-item>
                <el-form-item>
                  <el-button type="primary" @click="handleChangePassword" :loading="savingPassword">修改</el-button>
                </el-form-item>
              </el-form>
            </el-tab-pane>
          </el-tabs>
        </div>
      </el-col>

      <el-col :span="8">
        <div class="page-container text-center">
          <el-avatar :size="100" icon="UserFilled" />
          <h3 class="mt-20">{{ user?.username }}</h3>
          <p class="role-label">{{ getRoleLabel(user?.role || '') }}</p>
          <p class="text-secondary">{{ user?.email }}</p>
        </div>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
import { authApi } from '@/api'

const authStore = useAuthStore()

const activeTab = ref('info')
const savingProfile = ref(false)
const savingPassword = ref(false)

const user = computed(() => authStore.user)

const infoFormRef = ref<FormInstance>()
const infoForm = reactive({
  email: '',
  phone: ''
})

const infoRules: FormRules = {
  email: [
    { type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }
  ]
}

const passwordFormRef = ref<FormInstance>()
const passwordForm = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const validateConfirmPassword = (_rule: unknown, value: string, callback: (error?: Error) => void) => {
  if (value !== passwordForm.newPassword) {
    callback(new Error('两次输入的密码不一致'))
  } else {
    callback()
  }
}

const passwordRules: FormRules = {
  oldPassword: [{ required: true, message: '请输入原密码', trigger: 'blur' }],
  newPassword: [
    { required: true, message: '请输入新密码', trigger: 'blur' },
    { min: 6, message: '密码至少6位', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    { validator: validateConfirmPassword, trigger: 'blur' }
  ]
}

function getRoleLabel(role: string): string {
  const labels: Record<string, string> = {
    super_admin: '超级管理员',
    admin: '管理员',
    user: '普通用户'
  }
  return labels[role] || role
}

function loadUserInfo() {
  if (user.value) {
    infoForm.email = user.value.email
    infoForm.phone = user.value.phone || ''
  }
}

async function handleUpdateProfile() {
  if (!infoFormRef.value) return
  await infoFormRef.value.validate(async (valid) => {
    if (!valid) return
    savingProfile.value = true
    try {
      await authApi.updateProfile({ email: infoForm.email, phone: infoForm.phone })
      authStore.updateUser({ email: infoForm.email, phone: infoForm.phone })
      ElMessage.success('更新成功')
    } catch {
      ElMessage.error('更新失败')
    } finally {
      savingProfile.value = false
    }
  })
}

async function handleChangePassword() {
  if (!passwordFormRef.value) return
  await passwordFormRef.value.validate(async (valid) => {
    if (!valid) return
    savingPassword.value = true
    try {
      await authApi.updatePassword(passwordForm.oldPassword, passwordForm.newPassword)
      ElMessage.success('密码修改成功')
      passwordForm.oldPassword = ''
      passwordForm.newPassword = ''
      passwordForm.confirmPassword = ''
    } catch {
      ElMessage.error('修改失败')
    } finally {
      savingPassword.value = false
    }
  })
}

onMounted(loadUserInfo)
</script>

<style scoped lang="scss">
.profile {
  .role-label {
    color: #409EFF;
    font-size: 14px;
    margin: 8px 0;
  }

  .text-secondary {
    color: #909399;
    font-size: 13px;
  }
}
</style>
