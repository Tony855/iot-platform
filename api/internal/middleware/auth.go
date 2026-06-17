package middleware

import (
	"strings"

	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/pkg/response"
	"github.com/iot-platform/api/pkg/utils"
)

const (
	AuthorizationHeader = "Authorization"
	BearerPrefix        = "Bearer "
	UserIDKey           = "user_id"
	TenantIDKey         = "tenant_id"
	UsernameKey         = "username"
	RoleKey             = "role"
)

func AuthMiddleware(jwtManager *utils.JWTManager) gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader(AuthorizationHeader)
		if authHeader == "" {
			response.Unauthorized(c, "authorization header is required")
			c.Abort()
			return
		}

		if !strings.HasPrefix(authHeader, BearerPrefix) {
			response.Unauthorized(c, "invalid authorization header format")
			c.Abort()
			return
		}

		tokenString := strings.TrimPrefix(authHeader, BearerPrefix)

		claims, err := jwtManager.ValidateToken(tokenString)
		if err != nil {
			response.Unauthorized(c, "invalid or expired token")
			c.Abort()
			return
		}

		c.Set(UserIDKey, claims.UserID)
		c.Set(TenantIDKey, claims.TenantID)
		c.Set(UsernameKey, claims.Username)
		c.Set(RoleKey, claims.Role)

		c.Next()
	}
}

func GetUserID(c *gin.Context) uint {
	userID, _ := c.Get(UserIDKey)
	return userID.(uint)
}

func GetTenantID(c *gin.Context) uint {
	tenantID, _ := c.Get(TenantIDKey)
	return tenantID.(uint)
}

func GetUsername(c *gin.Context) string {
	username, _ := c.Get(UsernameKey)
	return username.(string)
}

func GetRole(c *gin.Context) string {
	role, _ := c.Get(RoleKey)
	return role.(string)
}
