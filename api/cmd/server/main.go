package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/iot-platform/api/internal/config"
	"github.com/iot-platform/api/internal/handler"
	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
	"github.com/iot-platform/api/internal/router"
	"github.com/iot-platform/api/internal/service"
	"github.com/iot-platform/api/pkg/utils"
	"github.com/redis/go-redis/v9"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

func main() {
	configPath := "configs/config.yaml"
	if envPath := os.Getenv("CONFIG_PATH"); envPath != "" {
		configPath = envPath
	}

	cfg, err := config.Load(configPath)
	if err != nil {
		log.Fatalf("Failed to load config: %v", err)
	}

	db, err := initDatabase(cfg)
	if err != nil {
		log.Fatalf("Failed to initialize database: %v", err)
	}

	if err := autoMigrate(db); err != nil {
		log.Fatalf("Failed to auto migrate: %v", err)
	}

	redisClient := initRedis(cfg)
	defer redisClient.Close()

	jwtManager := utils.NewJWTManager(
		cfg.JWT.Secret,
		parseDuration(cfg.JWT.AccessTokenExpire),
		parseDuration(cfg.JWT.RefreshTokenExpire),
	)

	mqttService := service.NewMQTTService(
		cfg.MQTT.Broker,
		cfg.MQTT.ClientID,
		cfg.MQTT.Username,
		cfg.MQTT.Password,
		cfg.MQTT.Topics,
	)

	if err := mqttService.Connect(); err != nil {
		log.Printf("Warning: Failed to connect to MQTT: %v", err)
	}
	defer mqttService.Disconnect()

	tenantRepo := repository.NewTenantRepository(db)
	userRepo := repository.NewUserRepository(db)
	deviceRepo := repository.NewDeviceRepository(db)
	groupRepo := repository.NewDeviceGroupRepository(db)
	alarmRepo := repository.NewAlarmRepository(db)
	otaRepo := repository.NewOTARepository(db)

	authService := service.NewAuthService(userRepo, tenantRepo, jwtManager)
	deviceService := service.NewDeviceService(deviceRepo, groupRepo, mqttService)
	groupService := service.NewDeviceGroupService(groupRepo)
	alarmService := service.NewAlarmService(alarmRepo)
	otaService := service.NewOTAService(otaRepo, mqttService)

	authHandler := handler.NewAuthHandler(authService)
	deviceHandler := handler.NewDeviceHandler(deviceService)
	deviceGroupHandler := handler.NewDeviceGroupHandler(groupService)
	alarmHandler := handler.NewAlarmHandler(alarmService)
	otaHandler := handler.NewOTAHandler(otaService)
	userHandler := handler.NewUserHandler(userRepo)
	tenantHandler := handler.NewTenantHandler(tenantRepo)

	r := router.NewRouter(
		authHandler,
		deviceHandler,
		deviceGroupHandler,
		alarmHandler,
		otaHandler,
		userHandler,
		tenantHandler,
		jwtManager,
	)

	engine := r.Setup(cfg.Server.Mode)

	srv := &http.Server{
		Addr:    cfg.Server.Addr(),
		Handler: engine,
	}

	go func() {
		log.Printf("Server starting on %s", cfg.Server.Addr())
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("Failed to start server: %v", err)
		}
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("Shutting down server...")

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := srv.Shutdown(ctx); err != nil {
		log.Fatal("Server forced to shutdown:", err)
	}

	log.Println("Server exited")
}

func initDatabase(cfg *config.Config) (*gorm.DB, error) {
	gormLogger := logger.Default.LogMode(logger.Info)

	db, err := gorm.Open(postgres.Open(cfg.Database.DSN()), &gorm.Config{
		Logger: gormLogger,
	})
	if err != nil {
		return nil, err
	}

	sqlDB, err := db.DB()
	if err != nil {
		return nil, err
	}

	sqlDB.SetMaxOpenConns(cfg.Database.MaxOpenConns)
	sqlDB.SetMaxIdleConns(cfg.Database.MaxIdleConns)
	sqlDB.SetConnMaxLifetime(time.Hour)

	return db, nil
}

func autoMigrate(db *gorm.DB) error {
	return db.AutoMigrate(
		&model.Tenant{},
		&model.User{},
		&model.Device{},
		&model.DeviceGroup{},
		&model.Alarm{},
		&model.Firmware{},
		&model.OTATask{},
		&model.OperationLog{},
	)
}

func initRedis(cfg *config.Config) *redis.Client {
	return redis.NewClient(&redis.Options{
		Addr:     cfg.Redis.Addr(),
		Password: cfg.Redis.Password,
		DB:       cfg.Redis.DB,
	})
}

func parseDuration(s string) time.Duration {
	d, err := time.ParseDuration(s)
	if err != nil {
		return 24 * time.Hour
	}
	return d
}
