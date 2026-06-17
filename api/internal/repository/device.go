package repository

import (
	"github.com/iot-platform/api/internal/model"
	"gorm.io/gorm"
)

type DeviceRepository struct {
	db *gorm.DB
}

func NewDeviceRepository(db *gorm.DB) *DeviceRepository {
	return &DeviceRepository{db: db}
}

func (r *DeviceRepository) Create(device *model.Device) error {
	return r.db.Create(device).Error
}

func (r *DeviceRepository) GetByID(id uint) (*model.Device, error) {
	var device model.Device
	err := r.db.First(&device, id).Error
	if err != nil {
		return nil, err
	}
	return &device, nil
}

func (r *DeviceRepository) GetByDeviceID(deviceID string) (*model.Device, error) {
	var device model.Device
	err := r.db.Where("device_id = ?", deviceID).First(&device).Error
	if err != nil {
		return nil, err
	}
	return &device, nil
}

func (r *DeviceRepository) List(tenantID uint, groupID *uint, status, keyword string, page, pageSize int) ([]model.Device, int64, error) {
	var devices []model.Device
	var total int64

	query := r.db.Model(&model.Device{}).Where("tenant_id = ?", tenantID)

	if groupID != nil {
		query = query.Where("group_id = ?", *groupID)
	}
	if status != "" {
		query = query.Where("status = ?", status)
	}
	if keyword != "" {
		query = query.Where("name ILIKE ? OR device_id ILIKE ?", "%"+keyword+"%", "%"+keyword+"%")
	}

	query.Count(&total)

	offset := (page - 1) * pageSize
	err := query.Preload("Group").Offset(offset).Limit(pageSize).Find(&devices).Error
	if err != nil {
		return nil, 0, err
	}

	return devices, total, nil
}

func (r *DeviceRepository) ListByIDs(tenantID uint, ids []uint) ([]model.Device, error) {
	var devices []model.Device
	err := r.db.Where("tenant_id = ? AND id IN ?", tenantID, ids).Find(&devices).Error
	return devices, err
}

func (r *DeviceRepository) Update(device *model.Device) error {
	return r.db.Save(device).Error
}

func (r *DeviceRepository) Delete(id uint) error {
	return r.db.Delete(&model.Device{}, id).Error
}

func (r *DeviceRepository) UpdateStatus(id uint, status string) error {
	updates := map[string]interface{}{"status": status}
	if status == "online" {
		updates["online_at"] = gorm.Expr("NOW()")
	} else if status == "offline" {
		updates["offline_at"] = gorm.Expr("NOW()")
	}
	return r.db.Model(&model.Device{}).Where("id = ?", id).Updates(updates).Error
}

// DeviceGroup

type DeviceGroupRepository struct {
	db *gorm.DB
}

func NewDeviceGroupRepository(db *gorm.DB) *DeviceGroupRepository {
	return &DeviceGroupRepository{db: db}
}

func (r *DeviceGroupRepository) Create(group *model.DeviceGroup) error {
	return r.db.Create(group).Error
}

func (r *DeviceGroupRepository) GetByID(id uint) (*model.DeviceGroup, error) {
	var group model.DeviceGroup
	err := r.db.First(&group, id).Error
	if err != nil {
		return nil, err
	}
	return &group, nil
}

func (r *DeviceGroupRepository) List(tenantID uint, parentID *uint) ([]model.DeviceGroup, error) {
	var groups []model.DeviceGroup
	query := r.db.Where("tenant_id = ?", tenantID)

	if parentID != nil {
		query = query.Where("parent_id = ?", *parentID)
	} else {
		query = query.Where("parent_id IS NULL")
	}

	err := query.Order("sort_order ASC").Find(&groups).Error
	return groups, err
}

func (r *DeviceGroupRepository) Update(group *model.DeviceGroup) error {
	return r.db.Save(group).Error
}

func (r *DeviceGroupRepository) Delete(id uint) error {
	return r.db.Delete(&model.DeviceGroup{}, id).Error
}
