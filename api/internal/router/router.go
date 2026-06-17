package router

import (
	"log"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/internal/handler"
	"github.com/iot-platform/api/internal/middleware"
	"github.com/iot-platform/api/pkg/utils"
)

type Router struct {
	engine          *gin.Engine
	authHandler     *handler.AuthHandler
	deviceHandler   *handler.DeviceHandler
	deviceGroupHandler *handler.DeviceGroupHandler
	alarmHandler    *handler.AlarmHandler
	otaHandler      *handler.OTAHandler
	userHandler     *handler.UserHandler
	tenantHandler   *handler.TenantHandler
	jwtManager      *utils.JWTManager
}

func NewRouter(
	authHandler *handler.AuthHandler,
	deviceHandler *handler.DeviceHandler,
	deviceGroupHandler *handler.DeviceGroupHandler,
	alarmHandler *handler.AlarmHandler,
	otaHandler *handler.OTAHandler,
	userHandler *handler.UserHandler,
	tenantHandler *handler.TenantHandler,
	jwtManager *utils.JWTManager,
) *Router {
	return &Router{
		authHandler:       authHandler,
		deviceHandler:     deviceHandler,
		deviceGroupHandler: deviceGroupHandler,
		alarmHandler:      alarmHandler,
		otaHandler:        otaHandler,
		userHandler:       userHandler,
		tenantHandler:     tenantHandler,
		jwtManager:        jwtManager,
	}
}

func (r *Router) Setup(mode string) *gin.Engine {
	gin.SetMode(mode)
	r.engine = gin.New()

	r.engine.Use(gin.Logger())
	r.engine.Use(gin.Recovery())
	r.engine.Use(middleware.CORSMiddleware())

	r.setupAuthRoutes()
	r.setupAPIRoutes()

	return r.engine
}

func (r *Router) setupAuthRoutes() {
	auth := r.engine.Group("/api/v1/auth")
	{
		auth.POST("/login", r.authHandler.Login)
		auth.POST("/register", r.authHandler.Register)
		auth.POST("/refresh", r.authHandler.Refresh)
		auth.POST("/logout", r.authHandler.Logout)
	}
}

func (r *Router) setupAPIRoutes() {
	api := r.engine.Group("/api/v1")
	api.Use(middleware.AuthMiddleware(r.jwtManager))
	api.Use(middleware.TenantMiddleware())
	api.Use(r.loggingMiddleware())

	r.setupDeviceRoutes(api)
	r.setupDeviceGroupRoutes(api)
	r.setupAlarmRoutes(api)
	r.setupOTARoutes(api)
	r.setupUserRoutes(api)
	r.setupTenantRoutes(api)
}

func (r *Router) setupDeviceRoutes(api *gin.RouterGroup) {
	devices := api.Group("/devices")
	{
		devices.GET("", r.deviceHandler.List)
		devices.POST("", r.deviceHandler.Create)
		devices.GET("/:id", r.deviceHandler.Get)
		devices.PUT("/:id", r.deviceHandler.Update)
		devices.DELETE("/:id", r.deviceHandler.Delete)
		devices.POST("/:id/control", r.deviceHandler.Control)
		devices.GET("/:id/telemetry", r.deviceHandler.GetTelemetry)
	}
}

func (r *Router) setupDeviceGroupRoutes(api *gin.RouterGroup) {
	groups := api.Group("/device-groups")
	{
		groups.GET("", r.deviceGroupHandler.List)
		groups.POST("", r.deviceGroupHandler.Create)
		groups.PUT("/:id", r.deviceGroupHandler.Update)
		groups.DELETE("/:id", r.deviceGroupHandler.Delete)
	}
}

func (r *Router) setupAlarmRoutes(api *gin.RouterGroup) {
	alarms := api.Group("/alarms")
	{
		alarms.GET("", r.alarmHandler.List)
		alarms.GET("/:id", r.alarmHandler.Get)
		alarms.PUT("/:id/acknowledge", r.alarmHandler.Acknowledge)
		alarms.PUT("/:id/resolve", r.alarmHandler.Resolve)
	}
}

func (r *Router) setupOTARoutes(api *gin.RouterGroup) {
	otas := api.Group("/otas")
	{
		otas.GET("", r.otaHandler.ListFirmwares)
		otas.POST("", r.otaHandler.CreateFirmware)
		otas.GET("/:id", r.otaHandler.GetFirmware)
		otas.DELETE("/:id", r.otaHandler.DeleteFirmware)
		otas.POST("/:id/deploy", r.otaHandler.DeployFirmware)
		otas.GET("/:id/tasks", r.otaHandler.GetTasks)
	}
}

func (r *Router) setupUserRoutes(api *gin.RouterGroup) {
	users := api.Group("/users")
	{
		users.GET("", r.userHandler.List)
		users.POST("", r.userHandler.Create)
		users.GET("/:id", r.userHandler.Get)
		users.PUT("/:id", r.userHandler.Update)
		users.DELETE("/:id", r.userHandler.Delete)
	}
}

func (r *Router) setupTenantRoutes(api *gin.RouterGroup) {
	tenants := api.Group("/tenants")
	{
		tenants.GET("", r.tenantHandler.List)
		tenants.POST("", r.tenantHandler.Create)
		tenants.GET("/:id", r.tenantHandler.Get)
		tenants.PUT("/:id", r.tenantHandler.Update)
		tenants.DELETE("/:id", r.tenantHandler.Delete)
	}
}

func (r *Router) loggingMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		path := c.Request.URL.Path
		method := c.Request.Method

		c.Next()

		latency := time.Since(start)
		status := c.Writer.Status()

		log.Printf("[%s] %s %d %v", method, path, status, latency)
	}
}
