package handler

import (
	"strconv"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/internal/middleware"
	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/service"
	"github.com/iot-platform/api/pkg/response"
)

type DeviceHandler struct {
	deviceService *service.DeviceService
}

func NewDeviceHandler(deviceService *service.DeviceService) *DeviceHandler {
	return &DeviceHandler{deviceService: deviceService}
}

func (h *DeviceHandler) List(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	groupIDStr := c.Query("group_id")
	status := c.Query("status")
	keyword := c.Query("keyword")

	var groupID *uint
	if groupIDStr != "" {
		id, err := strconv.ParseUint(groupIDStr, 10, 32)
		if err == nil {
			gid := uint(id)
			groupID = &gid
		}
	}

	devices, total, err := h.deviceService.List(tenantID, groupID, status, keyword, page, pageSize)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Page(c, devices, total, page, pageSize)
}

func (h *DeviceHandler) Create(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	var req model.DeviceCreateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	device, err := h.deviceService.Create(tenantID, req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, device)
}

func (h *DeviceHandler) Get(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid device id")
		return
	}

	device, err := h.deviceService.GetByID(tenantID, uint(id))
	if err != nil {
		response.NotFound(c, err.Error())
		return
	}

	response.Success(c, device)
}

func (h *DeviceHandler) Update(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid device id")
		return
	}

	var req model.DeviceUpdateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	device, err := h.deviceService.Update(tenantID, uint(id), req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, device)
}

func (h *DeviceHandler) Delete(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid device id")
		return
	}

	if err := h.deviceService.Delete(tenantID, uint(id)); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "device deleted", nil)
}

func (h *DeviceHandler) Control(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid device id")
		return
	}

	var req model.DeviceControlRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	if err := h.deviceService.Control(tenantID, uint(id), req.Command, req.Params); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "command sent", nil)
}

func (h *DeviceHandler) GetTelemetry(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid device id")
		return
	}

	var query model.TelemetryQuery
	if err := c.ShouldBindQuery(&query); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	data, err := h.deviceService.GetTelemetry(tenantID, uint(id), query)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, data)
}

// DeviceGroup

type DeviceGroupHandler struct {
	groupService *service.DeviceGroupService
}

func NewDeviceGroupHandler(groupService *service.DeviceGroupService) *DeviceGroupHandler {
	return &DeviceGroupHandler{groupService: groupService}
}

func (h *DeviceGroupHandler) List(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	parentIDStr := c.Query("parent_id")
	var parentID *uint
	if parentIDStr != "" {
		id, err := strconv.ParseUint(parentIDStr, 10, 32)
		if err == nil {
			pid := uint(id)
			parentID = &pid
		}
	}

	groups, err := h.groupService.List(tenantID, parentID)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, groups)
}

func (h *DeviceGroupHandler) Create(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	var req struct {
		Name     string `json:"name" binding:"required"`
		Code     string `json:"code"`
		ParentID *uint  `json:"parent_id"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	group, err := h.groupService.Create(tenantID, req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, group)
}

func (h *DeviceGroupHandler) Update(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid group id")
		return
	}

	var req struct {
		Name     string `json:"name"`
		Code     string `json:"code"`
		ParentID *uint  `json:"parent_id"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	group, err := h.groupService.Update(tenantID, uint(id), req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, group)
}

func (h *DeviceGroupHandler) Delete(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid group id")
		return
	}

	if err := h.groupService.Delete(tenantID, uint(id)); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "group deleted", nil)
}
