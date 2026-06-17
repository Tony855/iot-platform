package repository

import (
	"github.com/iot-platform/api/internal/model"
	"gorm.io/gorm"
)

type AlarmRepository struct {
	db *gorm.DB
}

func NewAlarmRepository(db *gorm.DB) *AlarmRepository {
	return &AlarmRepository{db: db}
}

func (r *AlarmRepository) Create(alarm *model.Alarm) error {
	return r.db.Create(alarm).Error
}

func (r *AlarmRepository) GetByID(id uint) (*model.Alarm, error) {
	var alarm model.Alarm
	err := r.db.Preload("Device").First(&alarm, id).Error
	if err != nil {
		return nil, err
	}
	return &alarm, nil
}

func (r *AlarmRepository) List(tenantID uint, query model.AlarmQuery, page, pageSize int) ([]model.Alarm, int64, error) {
	var alarms []model.Alarm
	var total int64

	db := r.db.Model(&model.Alarm{}).Where("tenant_id = ?", tenantID)

	if query.DeviceID != "" {
		db = db.Where("device_id = ?", query.DeviceID)
	}
	if query.Type != "" {
		db = db.Where("alarm_type = ?", query.Type)
	}
	if query.Level != "" {
		db = db.Where("level = ?", query.Level)
	}
	if query.Status != "" {
		db = db.Where("status = ?", query.Status)
	}
	if query.StartTime != nil {
		db = db.Where("occur_at >= ?", query.StartTime)
	}
	if query.EndTime != nil {
		db = db.Where("occur_at <= ?", query.EndTime)
	}

	db.Count(&total)

	offset := (page - 1) * pageSize
	err := db.Preload("Device").Order("created_at DESC").Offset(offset).Limit(pageSize).Find(&alarms).Error
	if err != nil {
		return nil, 0, err
	}

	return alarms, total, nil
}

func (r *AlarmRepository) Update(alarm *model.Alarm) error {
	return r.db.Save(alarm).Error
}

func (r *AlarmRepository) Acknowledge(id, userID uint) error {
	return r.db.Model(&model.Alarm{}).Where("id = ?", id).Updates(map[string]interface{}{
		"status":    "acknowledged",
		"ack_at":    gorm.Expr("NOW()"),
		"ack_user_id": userID,
	}).Error
}

func (r *AlarmRepository) Resolve(id, userID uint) error {
	return r.db.Model(&model.Alarm{}).Where("id = ?", id).Updates(map[string]interface{}{
		"status":    "resolved",
		"resolve_at": gorm.Expr("NOW()"),
		"resolve_user_id": userID,
	}).Error
}
