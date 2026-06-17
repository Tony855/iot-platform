package handler

import (
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/internal/middleware"
	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
	"github.com/iot-platform/api/pkg/response"
	"gorm.io/gorm"
)

type TenantHandler struct {
	tenantRepo *repository.TenantRepository
}

func NewTenantHandler(tenantRepo *repository.TenantRepository) *TenantHandler {
	return &TenantHandler{tenantRepo: tenantRepo}
}

func (h *TenantHandler) List(c *gin.Context) {
	role := middleware.GetRole(c)
	if role != "superadmin" {
		response.Forbidden(c, "insufficient permissions")
		return
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))

	tenants, total, err := h.tenantRepo.List(page, pageSize)
	if err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Page(c, tenants, total, page, pageSize)
}

func (h *TenantHandler) Create(c *gin.Context) {
	role := middleware.GetRole(c)
	if role != "superadmin" {
		response.Forbidden(c, "insufficient permissions")
		return
	}

	var req struct {
		Name      string     `json:"name" binding:"required"`
		Code      string     `json:"code" binding:"required"`
		Contact   string     `json:"contact"`
		Phone     string     `json:"phone"`
		Email     string     `json:"email"`
		Address   string     `json:"address"`
		Plan      string     `json:"plan"`
		ExpiresAt *time.Time `json:"expires_at"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	existing, _ := h.tenantRepo.GetByCode(req.Code)
	if existing != nil {
		response.BadRequest(c, "tenant code already exists")
		return
	}

	tenant := &model.Tenant{
		Name:      req.Name,
		Code:      req.Code,
		Contact:   req.Contact,
		Phone:     req.Phone,
		Email:     req.Email,
		Address:   req.Address,
		Plan:      req.Plan,
		ExpiresAt: req.ExpiresAt,
		Status:    1,
	}

	if err := h.tenantRepo.Create(tenant); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, tenant)
}

func (h *TenantHandler) Get(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)
	role := middleware.GetRole(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid tenant id")
		return
	}

	if role != "superadmin" && uint(id) != tenantID {
		response.Forbidden(c, "insufficient permissions")
		return
	}

	tenant, err := h.tenantRepo.GetByID(uint(id))
	if err != nil {
		if err == gorm.ErrRecordNotFound {
			response.NotFound(c, "tenant not found")
			return
		}
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, tenant)
}

func (h *TenantHandler) Update(c *gin.Context) {
	tenantID := middleware.GetTenantID(c)
	role := middleware.GetRole(c)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid tenant id")
		return
	}

	if role != "superadmin" && uint(id) != tenantID {
		response.Forbidden(c, "insufficient permissions")
		return
	}

	tenant, err := h.tenantRepo.GetByID(uint(id))
	if err != nil {
		if err == gorm.ErrRecordNotFound {
			response.NotFound(c, "tenant not found")
			return
		}
		response.InternalError(c, err.Error())
		return
	}

	var req struct {
		Name      string     `json:"name"`
		Contact   string     `json:"contact"`
		Phone     string     `json:"phone"`
		Email     string     `json:"email"`
		Address   string     `json:"address"`
		Plan      string     `json:"plan"`
		Status    *int       `json:"status"`
		ExpiresAt *time.Time `json:"expires_at"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		response.BadRequest(c, err.Error())
		return
	}

	if req.Name != "" {
		tenant.Name = req.Name
	}
	if req.Contact != "" {
		tenant.Contact = req.Contact
	}
	if req.Phone != "" {
		tenant.Phone = req.Phone
	}
	if req.Email != "" {
		tenant.Email = req.Email
	}
	if req.Address != "" {
		tenant.Address = req.Address
	}
	if req.Plan != "" {
		tenant.Plan = req.Plan
	}
	if req.Status != nil {
		tenant.Status = *req.Status
	}
	if req.ExpiresAt != nil {
		tenant.ExpiresAt = req.ExpiresAt
	}

	if err := h.tenantRepo.Update(tenant); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.Success(c, tenant)
}

func (h *TenantHandler) Delete(c *gin.Context) {
	role := middleware.GetRole(c)
	if role != "superadmin" {
		response.Forbidden(c, "insufficient permissions")
		return
	}

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		response.BadRequest(c, "invalid tenant id")
		return
	}

	if err := h.tenantRepo.Delete(uint(id)); err != nil {
		response.InternalError(c, err.Error())
		return
	}

	response.SuccessWithMessage(c, "tenant deleted", nil)
}
