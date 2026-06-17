package service

import (
	"errors"
	"time"

	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
)

type AlarmService struct {
	alarmRepo *repository.AlarmRepository
}

func NewAlarmService(alarmRepo *repository.AlarmRepository) *AlarmService {
	return &AlarmService{alarmRepo: alarmRepo}
}

func (s *AlarmService) Create(tenantID uint, req model.AlarmCreateRequest) (*model.Alarm, error) {
	occurAt := req.OccurAt
	if occurAt.IsZero() {
		occurAt = time.Now()
	}

	alarm := &model.Alarm{
		TenantID:  tenantID,
		DeviceID:  req.DeviceID,
		AlarmType: req.AlarmType,
		Level:     req.Level,
		Title:     req.Title,
		Content:   req.Content,
		Status:    "active",
		OccurAt:   occurAt,
	}

	if err := s.alarmRepo.Create(alarm); err != nil {
		return nil, err
	}

	return alarm, nil
}

func (s *AlarmService) GetByID(tenantID, id uint) (*model.Alarm, error) {
	alarm, err := s.alarmRepo.GetByID(id)
	if err != nil {
		return nil, errors.New("alarm not found")
	}

	if alarm.TenantID != tenantID {
		return nil, errors.New("alarm not found")
	}

	return alarm, nil
}

func (s *AlarmService) List(tenantID uint, query model.AlarmQuery, page, pageSize int) ([]model.Alarm, int64, error) {
	return s.alarmRepo.List(tenantID, query, page, pageSize)
}

func (s *AlarmService) Acknowledge(tenantID, id, userID uint) error {
	alarm, err := s.GetByID(tenantID, id)
	if err != nil {
		return err
	}

	if alarm.Status != "active" && alarm.Status != "acknowledged" {
		return errors.New("alarm cannot be acknowledged")
	}

	return s.alarmRepo.Acknowledge(id, userID)
}

func (s *AlarmService) Resolve(tenantID, id, userID uint) error {
	alarm, err := s.GetByID(tenantID, id)
	if err != nil {
		return err
	}

	if alarm.Status == "resolved" {
		return errors.New("alarm already resolved")
	}

	return s.alarmRepo.Resolve(id, userID)
}
