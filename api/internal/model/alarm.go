package model

import (
	"time"

	"gorm.io/gorm"
)

type Alarm struct {
	ID         uint           `gorm:"primarykey" json:"id"`
	CreatedAt  time.Time      `json:"created_at"`
	UpdatedAt  time.Time      `json:"updated_at"`
	DeletedAt  gorm.DeletedAt `gorm:"index" json:"-"`
	TenantID   uint           `gorm:"index;not null" json:"tenant_id"`
	DeviceID   uint           `gorm:"index;not null" json:"device_id"`
	Device     *Device        `gorm:"foreignKey:DeviceID" json:"device,omitempty"`
	AlarmType  string         `gorm:"size:100;not null" json:"alarm_type"`
	Level      string         `gorm:"size:50;not null" json:"level"`
	Title      string         `gorm:"size:255;not null" json:"title"`
	Content    string         `gorm:"type:text" json:"content"`
	Status     string         `gorm:"size:50;default:'active'" json:"status"`
	OccurAt    time.Time       `gorm:"index" json:"occur_at"`
	AckAt      *time.Time     `json:"ack_at"`
	ResolveAt  *time.Time     `json:"resolve_at"`
	AckUserID  *uint          `json:"ack_user_id"`
	ResolveUserID *uint       `json:"resolve_user_id"`
}

func (Alarm) TableName() string {
	return "alarms"
}

type AlarmQuery struct {
	DeviceID string `form:"device_id"`
	Type     string `form:"type"`
	Level    string `form:"level"`
	Status   string `form:"status"`
	StartTime *time.Time `form:"start_time"`
	EndTime   *time.Time `form:"end_time"`
}

type AlarmCreateRequest struct {
	DeviceID  uint      `json:"device_id" binding:"required"`
	AlarmType string    `json:"alarm_type" binding:"required"`
	Level     string    `json:"level" binding:"required"`
	Title     string    `json:"title" binding:"required"`
	Content   string    `json:"content"`
	OccurAt   time.Time `json:"occur_at"`
}
