package repository

import (
	"github.com/iot-platform/api/internal/model"
	"gorm.io/gorm"
)

type OTARepository struct {
	db *gorm.DB
}

func NewOTARepository(db *gorm.DB) *OTARepository {
	return &OTARepository{db: db}
}

// Firmware

func (r *OTARepository) CreateFirmware(firmware *model.Firmware) error {
	return r.db.Create(firmware).Error
}

func (r *OTARepository) GetFirmwareByID(id uint) (*model.Firmware, error) {
	var firmware model.Firmware
	err := r.db.First(&firmware, id).Error
	if err != nil {
		return nil, err
	}
	return &firmware, nil
}

func (r *OTARepository) ListFirmwares(tenantID uint, deviceType, modelName string, page, pageSize int) ([]model.Firmware, int64, error) {
	var firmwares []model.Firmware
	var total int64

	query := r.db.Model(&model.Firmware{}).Where("tenant_id = ?", tenantID)

	if deviceType != "" {
		query = query.Where("device_type = ?", deviceType)
	}
	if modelName != "" {
		query = query.Where("model = ?", modelName)
	}

	query.Count(&total)

	offset := (page - 1) * pageSize
	err := query.Order("created_at DESC").Offset(offset).Limit(pageSize).Find(&firmwares).Error
	if err != nil {
		return nil, 0, err
	}

	return firmwares, total, nil
}

func (r *OTARepository) DeleteFirmware(id uint) error {
	return r.db.Delete(&model.Firmware{}, id).Error
}

// OTA Tasks

func (r *OTARepository) CreateTask(task *model.OTATask) error {
	return r.db.Create(task).Error
}

func (r *OTARepository) GetTaskByID(id uint) (*model.OTATask, error) {
	var task model.OTATask
	err := r.db.Preload("Firmware").Preload("Device").First(&task, id).Error
	if err != nil {
		return nil, err
	}
	return &task, nil
}

func (r *OTARepository) ListTasks(tenantID uint, query model.OTATaskQuery, page, pageSize int) ([]model.OTATask, int64, error) {
	var tasks []model.OTATask
	var total int64

	db := r.db.Model(&model.OTATask{}).Where("tenant_id = ?", tenantID)

	if query.FirmwareID != 0 {
		db = db.Where("firmware_id = ?", query.FirmwareID)
	}
	if query.DeviceID != 0 {
		db = db.Where("device_id = ?", query.DeviceID)
	}
	if query.Status != "" {
		db = db.Where("status = ?", query.Status)
	}

	db.Count(&total)

	offset := (page - 1) * pageSize
	err := db.Preload("Firmware").Preload("Device").Order("created_at DESC").Offset(offset).Limit(pageSize).Find(&tasks).Error
	if err != nil {
		return nil, 0, err
	}

	return tasks, total, nil
}

func (r *OTARepository) UpdateTask(task *model.OTATask) error {
	return r.db.Save(task).Error
}

func (r *OTARepository) GetTasksByDeviceID(deviceID uint) ([]model.OTATask, error) {
	var tasks []model.OTATask
	err := r.db.Where("device_id = ?", deviceID).Order("created_at DESC").Find(&tasks).Error
	return tasks, err
}
