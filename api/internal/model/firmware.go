package model

import (
	"time"

	"gorm.io/gorm"
)

type Firmware struct {
	ID          uint           `gorm:"primarykey" json:"id"`
	CreatedAt   time.Time      `json:"created_at"`
	UpdatedAt   time.Time      `json:"updated_at"`
	DeletedAt   gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID    uint           `gorm:"index;not null" json:"tenant_id"`
	Name        string         `gorm:"size:255;not null" json:"name"`
	Version     string         `gorm:"size:100;not null" json:"version"`
	Type        string         `gorm:"size:50;default:'device'" json:"type"`
	DeviceType  string         `gorm:"size:100" json:"device_type"`
	Model       string         `gorm:"size:100" json:"model"`
	Description string         `gorm:"type:text" json:"description"`
	FileName    string         `gorm:"size:500" json:"file_name"`
	FileSize    int64          `json:"file_size"`
	FilePath    string         `gorm:"size:500" json:"file_path"`
	CheckSum    string         `gorm:"size:255" json:"check_sum"`
	Status      int            `gorm:"default:1" json:"status"`
	DownloadURL string         `gorm:"size:500" json:"download_url"`
}

func (Firmware) TableName() string {
	return "firmwares"
}

type FirmwareCreateRequest struct {
	Name        string `json:"name" binding:"required"`
	Version     string `json:"version" binding:"required"`
	Type        string `json:"type"`
	DeviceType  string `json:"device_type"`
	Model       string `json:"model"`
	Description string `json:"description"`
}

type FirmwareDeployRequest struct {
	DeviceIDs   []uint `json:"device_ids" binding:"required"`
	Version     string `json:"version" binding:"required"`
	ForceUpdate bool   `json:"force_update"`
}
