package handler

import (
	"strconv"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/internal/middleware"
	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/service"
	"github.com/iot-platform/api/pkg/response"
)

type OTAHandler struct {
	otaService *service.OTAService
}

func NewOTAHandler(otaService *service.OTAService) *OTAHandler {
	return &OTAHandler{otaService: otaService}
}

func (h *OTAHandler) ListFirmwares(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	deviceType := c.Query("device_type")
	modelName := c.Query("model")

	firmwares, total, err := h.otaService.ListFirmwares(tenantID, deviceType, modelName, page, pageSize)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Page(c, firmwares, total, page, pageSize)
}

func (h *OTAHandler) CreateFirmware(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	var req model.FirmwareCreateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	firmware, err := h.otaService.CreateFirmware(tenantID, req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, firmware)
}

func (h *OTAHandler) GetFirmware(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid firmware id")
		return
	}

	firmware, err := h.otaService.GetFirmwareByID(tenantID, uint(id))
	if err != nil {
		response.NotFound(c, err.Error())
		return
	}

	response.Success(c, firmware)
}

func (h *OTAHandler) DeleteFirmware(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid firmware id")
		return
	}

	if err := h.otaService.DeleteFirmware(tenantID, uint(id)); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "firmware deleted", nil)
}

func (h *OTAHandler) DeployFirmware(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid firmware id")
		return
	}

	var req model.FirmwareDeployRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	tasks, err := h.otaService.DeployFirmware(tenantID, uint(id), req)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, tasks)
}

func (h *OTAHandler) GetTasks(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid firmware id")
		return
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))

	tasks, total, err := h.otaService.GetTasks(tenantID, uint(id), page, pageSize)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Page(c, tasks, total, page, pageSize)
}
