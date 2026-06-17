package service

import (
	"errors"
	"time"

	"github.com/iot-platform/api/internal/model"
	"github.com/iot-platform/api/internal/repository"
	"github.com/iot-platform/api/pkg/utils"
	"gorm.io/gorm"
)

type AuthService struct {
	userRepo    *repository.UserRepository
	tenantRepo  *repository.TenantRepository
	jwtManager  *utils.JWTManager
}

func NewAuthService(userRepo *repository.UserRepository, tenantRepo *repository.TenantRepository, jwtManager *utils.JWTManager) *AuthService {
	return &AuthService{
		userRepo:   userRepo,
		tenantRepo: tenantRepo,
		jwtManager: jwtManager,
	}
}

type LoginRequest struct {
	Username string `json:"username" binding:"required"`
	Password string `json:"password" binding:"required"`
}

type RegisterRequest struct {
	TenantCode string `json:"tenant_code" binding:"required"`
	Username   string `json:"username" binding:"required,min=3,max=100"`
	Password   string `json:"password" binding:"required,min=6"`
	Email      string `json:"email"`
	Phone      string `json:"phone"`
	Nickname   string `json:"nickname"`
}

type AuthResponse struct {
	AccessToken  string       `json:"access_token"`
	RefreshToken string       `json:"refresh_token"`
	ExpiresAt    time.Time    `json:"expires_at"`
	User         *model.User  `json:"user"`
	Tenant       *model.Tenant `json:"tenant"`
}

func (s *AuthService) Login(req LoginRequest, ip string) (*AuthResponse, error) {
	user, err := s.userRepo.GetByUsername(req.Username)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, errors.New("invalid username or password")
		}
		return nil, err
	}

	if !utils.CheckPassword(req.Password, user.Password) {
		return nil, errors.New("invalid username or password")
	}

	if user.Status != 1 {
		return nil, errors.New("user account is disabled")
	}

	tenant, err := s.tenantRepo.GetByID(user.TenantID)
	if err != nil {
		return nil, err
	}

	s.userRepo.UpdateLoginInfo(user.ID, ip)

	accessToken, err := s.jwtManager.GenerateAccessToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	refreshToken, err := s.jwtManager.GenerateRefreshToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	expiresAt := time.Now().Add(24 * time.Hour)

	return &AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		ExpiresAt:    expiresAt,
		User:         user,
		Tenant:       tenant,
	}, nil
}

func (s *AuthService) Register(req RegisterRequest) (*AuthResponse, error) {
	tenant, err := s.tenantRepo.GetByCode(req.TenantCode)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, errors.New("tenant not found")
		}
		return nil, err
	}

	existingUser, _ := s.userRepo.GetByUsername(req.Username)
	if existingUser != nil {
		return nil, errors.New("username already exists")
	}

	hashedPassword, err := utils.HashPassword(req.Password)
	if err != nil {
		return nil, err
	}

	user := &model.User{
		TenantID: tenant.ID,
		Username: req.Username,
		Password: hashedPassword,
		Email:    req.Email,
		Phone:    req.Phone,
		Nickname: req.Nickname,
		Role:     "user",
		Status:   1,
	}

	if err := s.userRepo.Create(user); err != nil {
		return nil, err
	}

	accessToken, err := s.jwtManager.GenerateAccessToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	refreshToken, err := s.jwtManager.GenerateRefreshToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	expiresAt := time.Now().Add(24 * time.Hour)

	return &AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		ExpiresAt:    expiresAt,
		User:         user,
		Tenant:       tenant,
	}, nil
}

func (s *AuthService) Refresh(refreshToken string) (*AuthResponse, error) {
	claims, err := s.jwtManager.ValidateToken(refreshToken)
	if err != nil {
		return nil, errors.New("invalid refresh token")
	}

	user, err := s.userRepo.GetByID(claims.UserID)
	if err != nil {
		return nil, err
	}

	if user.Status != 1 {
		return nil, errors.New("user account is disabled")
	}

	tenant, err := s.tenantRepo.GetByID(user.TenantID)
	if err != nil {
		return nil, err
	}

	newAccessToken, err := s.jwtManager.GenerateAccessToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	newRefreshToken, err := s.jwtManager.GenerateRefreshToken(user.ID, user.TenantID, user.Username, user.Role)
	if err != nil {
		return nil, err
	}

	expiresAt := time.Now().Add(24 * time.Hour)

	return &AuthResponse{
		AccessToken:  newAccessToken,
		RefreshToken: newRefreshToken,
		ExpiresAt:    expiresAt,
		User:         user,
		Tenant:       tenant,
	}, nil
}

func (s *AuthService) Logout(userID uint) error {
	return nil
}
