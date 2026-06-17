package middleware

import (
	"github.com/gin-gonic/gin"
	"github.com/iot-platform/api/pkg/response"
)

func TenantMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		tenantID := GetTenantID(c)
		if tenantID == 0 {
			response.Unauthorized(c, "tenant not found in token")
			c.Abort()
			return
		}

		role := GetRole(c)
		if role == "superadmin" {
			c.Next()
			return
		}

		c.Next()
	}
}

func RequireRole(roles ...string) gin.HandlerFunc {
	return func(c *gin.Context) {
		userRole := GetRole(c)

		for _, role := range roles {
			if userRole == role {
				c.Next()
				return
			}
		}

		response.Forbidden(c, "insufficient permissions")
		c.Abort()
	}
}
