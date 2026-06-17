package service

import (
	"encoding/json"
	"errors"
	"time"

	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
	"github.com/iot-platform/api/pkg/utils"
	"gorm.io/gorm"
)

type DeviceService struct {
	deviceRepo     *repository.DeviceRepository
	groupRepo      *repository.DeviceGroupRepository
	mqttService    *MQTTService
}

func NewDeviceService(deviceRepo *repository.DeviceRepository, groupRepo *repository.DeviceGroupRepository, mqttService *MQTTService) *DeviceService {
	return &DeviceService{
		deviceRepo:  deviceRepo,
		groupRepo:   groupRepo,
		mqttService: mqttService,
	}
}

func (s *DeviceService) Create(tenantID uint, req model.DeviceCreateRequest) (*model.Device, error) {
	deviceID := req.DeviceID
	if deviceID == "" {
		deviceID = utils.GenerateDeviceID()
	}

	existing, _ := s.deviceRepo.GetByDeviceID(deviceID)
	if existing != nil {
		return nil, errors.New("device_id already exists")
	}

	device := &model.Device{
		TenantID:     tenantID,
		DeviceID:     deviceID,
		Name:         req.Name,
		Type:         req.Type,
		Model:        req.Model,
		Manufacturer: req.Manufacturer,
		GroupID:      req.GroupID,
		Metadata:     req.Metadata,
		FirmwareVer:  req.FirmwareVer,
		Location:     req.Location,
		Status:       "offline",
	}

	if err := s.deviceRepo.Create(device); err != nil {
		return nil, err
	}

	return device, nil
}

func (s *DeviceService) GetByID(tenantID, id uint) (*model.Device, error) {
	device, err := s.deviceRepo.GetByID(id)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, errors.New("device not found")
		}
		return nil, err
	}

	if device.TenantID != tenantID {
		return nil, errors.New("device not found")
	}

	return device, nil
}

func (s *DeviceService) List(tenantID uint, groupID *uint, status, keyword string, page, pageSize int) ([]model.Device, int64, error) {
	return s.deviceRepo.List(tenantID, groupID, status, keyword, page, pageSize)
}

func (s *DeviceService) Update(tenantID, id uint, req model.DeviceUpdateRequest) (*model.Device, error) {
	device, err := s.GetByID(tenantID, id)
	if err != nil {
		return nil, err
	}

	if req.Name != "" {
		device.Name = req.Name
	}
	if req.Type != "" {
		device.Type = req.Type
	}
	if req.Model != "" {
		device.Model = req.Model
	}
	if req.Manufacturer != "" {
		device.Manufacturer = req.Manufacturer
	}
	if req.GroupID != nil {
		device.GroupID = req.GroupID
	}
	if req.Metadata != "" {
		device.Metadata = req.Metadata
	}
	if req.FirmwareVer != "" {
		device.FirmwareVer = req.FirmwareVer
	}
	if req.IPAddress != "" {
		device.IPAddress = req.IPAddress
	}
	if req.Location != "" {
		device.Location = req.Location
	}

	if err := s.deviceRepo.Update(device); err != nil {
		return nil, err
	}

	return device, nil
}

func (s *DeviceService) Delete(tenantID, id uint) error {
	device, err := s.GetByID(tenantID, id)
	if err != nil {
		return err
	}

	return s.deviceRepo.Delete(device.ID)
}

func (s *DeviceService) Control(tenantID, deviceID uint, command string, params map[string]interface{}) error {
	device, err := s.GetByID(tenantID, deviceID)
	if err != nil {
		return err
	}

	if device.Status != "online" {
		return errors.New("device is offline")
	}

	payload := map[string]interface{}{
		"command": command,
		"params":  params,
		"timestamp": time.Now().Unix(),
	}

	payloadBytes, _ := json.Marshal(payload)

	err = s.mqttService.PublishControl(device.DeviceID, payloadBytes)
	if err != nil {
		return errors.New("failed to send command: " + err.Error())
	}

	return nil
}

func (s *DeviceService) GetTelemetry(tenantID, deviceID uint, query model.TelemetryQuery) ([]map[string]interface{}, error) {
	_, err := s.GetByID(tenantID, deviceID)
	if err != nil {
		return nil, err
	}

	var data []map[string]interface{}

	startTime := query.StartTime
	if startTime == nil {
		t := time.Now().Add(-24 * time.Hour)
		startTime = &t
	}

	endTime := query.EndTime
	if endTime == nil {
		now := time.Now()
		endTime = &now
	}

	return data, nil
}

// Device Group

type DeviceGroupService struct {
	groupRepo *repository.DeviceGroupRepository
}

func NewDeviceGroupService(groupRepo *repository.DeviceGroupRepository) *DeviceGroupService {
	return &DeviceGroupService{groupRepo: groupRepo}
}

func (s *DeviceGroupService) Create(tenantID uint, req struct {
	Name     string `json:"name" binding:"required"`
	Code     string `json:"code"`
	ParentID *uint  `json:"parent_id"`
}) (*model.DeviceGroup, error) {
	group := &model.DeviceGroup{
		TenantID: tenantID,
		Name:     req.Name,
		Code:     req.Code,
		ParentID: req.ParentID,
	}

	if err := s.groupRepo.Create(group); err != nil {
		return nil, err
	}

	return group, nil
}

func (s *DeviceGroupService) List(tenantID uint, parentID *uint) ([]model.DeviceGroup, error) {
	return s.groupRepo.List(tenantID, parentID)
}

func (s *DeviceGroupService) Update(tenantID, id uint, req struct {
	Name     string `json:"name"`
	Code     string `json:"code"`
	ParentID *uint  `json:"parent_id"`
}) (*model.DeviceGroup, error) {
	group, err := s.groupRepo.GetByID(id)
	if err != nil {
		return nil, errors.New("group not found")
	}

	if group.TenantID != tenantID {
		return nil, errors.New("group not found")
	}

	if req.Name != "" {
		group.Name = req.Name
	}
	if req.Code != "" {
		group.Code = req.Code
	}
	if req.ParentID != nil {
		group.ParentID = req.ParentID
	}

	if err := s.groupRepo.Update(group); err != nil {
		return nil, err
	}

	return group, nil
}

func (s *DeviceGroupService) Delete(tenantID, id uint) error {
	group, err := s.groupRepo.GetByID(id)
	if err != nil {
		return errors.New("group not found")
	}

	if group.TenantID != tenantID {
		return errors.New("group not found")
	}

	return s.groupRepo.Delete(id)
}
