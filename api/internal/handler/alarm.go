package handler

import (
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/internal/middleware"
	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/service"
	"github.com/iot-platform/api/pkg/response"
)

type AlarmHandler struct {
	alarmService *service.AlarmService
}

func NewAlarmHandler(alarmService *service.AlarmService) *AlarmHandler {
	return &AlarmHandler{alarmService: alarmService}
}

func (h *AlarmHandler) List(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))

	var query model.AlarmQuery
	query.DeviceID = c.Query("device_id")
	query.Type = c.Query("type")
	query.Level = c.Query("level")
	query.Status = c.Query("status")

	if startTimeStr := c.Query("start_time"); startTimeStr != "" {
		if t, err := time.Parse(time.RFC3339, startTimeStr); err == nil {
			query.StartTime = &t
		}
	}
	if endTimeStr := c.Query("end_time"); endTimeStr != "" {
		if t, err := time.Parse(time.RFC3339, endTimeStr); err == nil {
			query.EndTime = &t
		}
	}

	alarms, total, err := h.alarmService.List(tenantID, query, page, pageSize)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Page(c, alarms, total, page, pageSize)
}

func (h *AlarmHandler) Get(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid alarm id")
		return
	}

	alarm, err := h.alarmService.GetByID(tenantID, uint(id))
	if err != nil {
		response.NotFound(c, err.Error())
		return
	}

	response.Success(c, alarm)
}

func (h *AlarmHandler) Acknowledge(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)
	userID := middleware.GetUserID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid alarm id")
		return
	}

	if err := h.alarmService.Acknowledge(tenantID, uint(id), userID); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "alarm acknowledged", nil)
}

func (h *AlarmHandler) Resolve(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)
	userID := middleware.GetUserID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid alarm id")
		return
	}

	if err := h.alarmService.Resolve(tenantID, uint(id), userID); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "alarm resolved", nil)
}
