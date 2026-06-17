package model

import (
	"time"

	"gorm.io/gorm"
)

type OTATask struct {
	ID           uint           `gorm:"primarykey" json:"id"`
	CreatedAt    time.Time      `json:"created_at"`
	UpdatedAt    time.Time      `json:"updated_at"`
	DeletedAt    gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID     uint           `gorm:"index;not null" json:"tenant_id"`
	FirmwareID   uint           `gorm:"index;not null" json:"firmware_id"`
	Firmware     *Firmware      `gorm:"foreignKey:FirmwareID" json:"firmware,omitempty"`
	DeviceID     uint           `gorm:"index;not null" json:"device_id"`
	Device       *Device        `gorm:"foreignKey:DeviceID" json:"device,omitempty"`
	Status       string         `gorm:"size:50;default:'pending'" json:"status"`
	Progress     int            `gorm:"default:0" json:"progress"`
	ErrorMsg     string         `gorm:"type:text" json:"error_msg"`
	StartedAt    *time.Time     `json:"started_at"`
	CompletedAt  *time.Time     `json:"completed_at"`
	DownloadURL  string         `gorm:"size:500" json:"download_url"`
	CheckSum     string         `gorm:"size:255" json:"check_sum"`
}

func (OTATask) TableName() string {
	return "ota_tasks"
}

type OTATaskQuery struct {
	FirmwareID uint   `form:"firmware_id"`
	DeviceID   uint   `form:"device_id"`
	Status     string `form:"status"`
}

const (
	OTATaskStatusPending    = "pending"
	OTATaskStatusDownloading = "downloading"
	OTATaskStatusInstalling  = "installing"
	OTATaskStatusCompleted   = "completed"
	OTATaskStatusFailed      = "failed"
)
