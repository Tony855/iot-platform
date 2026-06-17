package model

import (
	"time"

	"gorm.io/gorm"
)

type Device struct {
	ID           uint           `gorm:"primarykey" json:"id"`
	CreatedAt    time.Time      `json:"created_at"`
	UpdatedAt    time.Time      `json:"updated_at"`
	DeletedAt    gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID     uint           `gorm:"index;not null" json:"tenant_id"`
	DeviceID     string         `gorm:"size:100;uniqueIndex;not null" json:"device_id"`
	Name         string         `gorm:"size:255;not null" json:"name"`
	Type         string         `gorm:"size:100" json:"type"`
	Model        string         `gorm:"size:100" json:"model"`
	Manufacturer string         `gorm:"size:255" json:"manufacturer"`
	GroupID      *uint          `gorm:"index" json:"group_id"`
	Status       string         `gorm:"size:50;default:'offline'" json:"status"`
	OnlineAt     *time.Time     `json:"online_at"`
	OfflineAt    *time.Time     `json:"offline_at"`
	Metadata     string         `gorm:"type:text" json:"metadata"`
	FirmwareVer  string         `gorm:"size:100" json:"firmware_ver"`
	IPAddress    string         `gorm:"size:100" json:"ip_address"`
	Location     string         `gorm:"size:500" json:"location"`
}

func (Device) TableName() string {
	return "devices"
}

type DeviceGroup struct {
	ID        uint           `gorm:"primarykey" json:"id"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID  uint           `gorm:"index;not null" json:"tenant_id"`
	Name      string         `gorm:"size:255;not null" json:"name"`
	Code      string         `gorm:"size:100" json:"code"`
	ParentID  *uint          `gorm:"index" json:"parent_id"`
	SortOrder int            `gorm:"default:0" json:"sort_order"`
}

func (DeviceGroup) TableName() string {
	return "device_groups"
}

type DeviceCreateRequest struct {
	Name         string  `json:"name" binding:"required"`
	DeviceID     string  `json:"device_id"`
	Type         string  `json:"type"`
	Model        string  `json:"model"`
	Manufacturer string  `json:"manufacturer"`
	GroupID      *uint   `json:"group_id"`
	Metadata     string  `json:"metadata"`
	FirmwareVer  string  `json:"firmware_ver"`
	Location     string  `json:"location"`
}

type DeviceUpdateRequest struct {
	Name         string  `json:"name"`
	Type         string  `json:"type"`
	Model        string  `json:"model"`
	Manufacturer string  `json:"manufacturer"`
	GroupID      *uint   `json:"group_id"`
	Metadata     string  `json:"metadata"`
	FirmwareVer  string  `json:"firmware_ver"`
	IPAddress    string  `json:"ip_address"`
	Location     string  `json:"location"`
}

type DeviceControlRequest struct {
	Command string                 `json:"command" binding:"required"`
	Params  map[string]interface{} `json:"params"`
}

type TelemetryQuery struct {
	StartTime *time.Time `form:"start_time"`
	EndTime   *time.Time `form:"end_time"`
	Metric    string     `form:"metric"`
	Limit     int        `form:"limit,default=100"`
}
