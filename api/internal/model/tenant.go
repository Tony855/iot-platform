package model

import (
	"time"

	"gorm.io/gorm"
)

type Tenant struct {
	ID        uint           `gorm:"primarykey" json:"id"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
	Name      string         `gorm:"size:255;not null" json:"name"`
	Code      string         `gorm:"size:100;uniqueIndex;not null" json:"code"`
	Status    int            `gorm:"default:1" json:"status"`
	Logo      string         `gorm:"size:500" json:"logo"`
	Contact   string         `gorm:"size:255" json:"contact"`
	Phone     string         `gorm:"size:50" json:"phone"`
	Email     string         `gorm:"size:255" json:"email"`
	Address   string         `gorm:"size:500" json:"address"`
	Plan      string         `gorm:"size:50;default:'basic'" json:"plan"`
	ExpiresAt *time.Time     `json:"expires_at"`
}

func (Tenant) TableName() string {
	return "tenants"
}
