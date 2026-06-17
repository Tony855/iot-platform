package service

import (
	"errors"
	"fmt"
	"time"

	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
)

type OTAService struct {
	otaRepo     *repository.OTARepository
	mqttService *MQTTService
}

func NewOTAService(otaRepo *repository.OTARepository, mqttService *MQTTService) *OTAService {
	return &OTAService{
		otaRepo:     otaRepo,
		mqttService: mqttService,
	}
}

func (s *OTAService) CreateFirmware(tenantID uint, req model.FirmwareCreateRequest) (*model.Firmware, error) {
	firmware := &model.Firmware{
		TenantID:    tenantID,
		Name:        req.Name,
		Version:     req.Version,
		Type:        req.Type,
		DeviceType:  req.DeviceType,
		Model:       req.Model,
		Description: req.Description,
		Status:      1,
	}

	if err := s.otaRepo.CreateFirmware(firmware); err != nil {
		return nil, err
	}

	return firmware, nil
}

func (s *OTAService) GetFirmwareByID(tenantID, id uint) (*model.Firmware, error) {
	firmware, err := s.otaRepo.GetFirmwareByID(id)
	if err != nil {
		return nil, errors.New("firmware not found")
	}

	if firmware.TenantID != tenantID {
		return nil, errors.New("firmware not found")
	}

	return firmware, nil
}

func (s *OTAService) ListFirmwares(tenantID uint, deviceType, model string, page, pageSize int) ([]model.Firmware, int64, error) {
	return s.otaRepo.ListFirmwares(tenantID, deviceType, model, page, pageSize)
}

func (s *OTAService) DeleteFirmware(tenantID, id uint) error {
	firmware, err := s.GetFirmwareByID(tenantID, id)
	if err != nil {
		return err
	}

	return s.otaRepo.DeleteFirmware(firmware.ID)
}

func (s *OTAService) DeployFirmware(tenantID, firmwareID uint, req model.FirmwareDeployRequest) ([]model.OTATask, error) {
	firmware, err := s.GetFirmwareByID(tenantID, firmwareID)
	if err != nil {
		return nil, err
	}

	if len(req.DeviceIDs) == 0 {
		return nil, errors.New("no devices specified")
	}

	var tasks []model.OTATask

	for _, deviceID := range req.DeviceIDs {
		task := &model.OTATask{
			TenantID:    tenantID,
			FirmwareID: firmwareID,
			DeviceID:   deviceID,
			Status:     model.OTATaskStatusPending,
			DownloadURL: firmware.DownloadURL,
			CheckSum:   firmware.CheckSum,
		}

		if err := s.otaRepo.CreateTask(task); err != nil {
			return nil, err
		}

		tasks = append(tasks, *task)

		notifyPayload := map[string]interface{}{
			"type":       "ota_upgrade",
			"task_id":    task.ID,
			"version":    firmware.Version,
			"download_url": firmware.DownloadURL,
			"check_sum":  firmware.CheckSum,
			"force":      req.ForceUpdate,
			"timestamp":  time.Now().Unix(),
		}

		s.mqttService.PublishUpgradeNotification(deviceID, notifyPayload)
	}

	return tasks, nil
}

func (s *OTAService) GetTasks(tenantID, firmwareID uint, page, pageSize int) ([]model.OTATask, int64, error) {
	query := model.OTATaskQuery{
		FirmwareID: firmwareID,
	}
	return s.otaRepo.ListTasks(tenantID, query, page, pageSize)
}

func (s *OTAService) UpdateTaskStatus(taskID uint, status string, progress int, errorMsg string) error {
	task, err := s.otaRepo.GetTaskByID(taskID)
	if err != nil {
		return err
	}

	task.Status = status
	task.Progress = progress
	if errorMsg != "" {
		task.ErrorMsg = errorMsg
	}

	now := time.Now()
	switch status {
	case model.OTATaskStatusDownloading:
		task.StartedAt = &now
	case model.OTATaskStatusCompleted, model.OTATaskStatusFailed:
		task.CompletedAt = &now
	}

	return s.otaRepo.UpdateTask(task)
}

func (s *OTAService) UploadFirmware(tenantID uint, filePath string, req model.FirmwareCreateRequest) (*model.Firmware, error) {
	firmware := &model.Firmware{
		TenantID:    tenantID,
		Name:        req.Name,
		Version:     req.Version,
		Type:        req.Type,
		DeviceType:  req.DeviceType,
		Model:       req.Model,
		Description: req.Description,
		FilePath:    filePath,
		Status:      1,
		DownloadURL: fmt.Sprintf("http://minio:9000/iot-firmware/%s", filePath),
	}

	if err := s.otaRepo.CreateFirmware(firmware); err != nil {
		return nil, err
	}

	return firmware, nil
}
