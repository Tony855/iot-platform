package model

import (
	"time"

	"gorm.io/gorm"
)

type OperationLog struct {
	ID         uint           `gorm:"primarykey" json:"id"`
	CreatedAt  time.Time      `json:"created_at"`
	UpdatedAt  time.Time      `json:"updated_at"`
	DeletedAt  gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID   uint           `gorm:"index" json:"tenant_id"`
	UserID     uint           `gorm:"index" json:"user_id"`
	Username   string         `gorm:"size:100" json:"username"`
	Action     string         `gorm:"size:100;not null" json:"action"`
	Resource   string         `gorm:"size:100;not null" json:"resource"`
	ResourceID uint           `json:"resource_id"`
	Method     string         `gorm:"size:10" json:"method"`
	Path       string         `gorm:"size:500" json:"path"`
	IP         string         `gorm:"size:100" json:"ip"`
	UserAgent  string         `gorm:"size:500" json:"user_agent"`
	Status     int            `json:"status"`
	ErrorMsg   string         `gorm:"type:text" json:"error_msg"`
	Params     string         `gorm:"type:text" json:"params"`
	Duration   int            `json:"duration"`
}

func (OperationLog) TableName() string {
	return "operation_logs"
}
