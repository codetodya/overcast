package auth

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"
)

func init() {
	gin.SetMode(gin.TestMode)
}

func TestFirebaseAuthMiddleware_MissingHeader(t *testing.T) {
	r := gin.New()
	r.Use(FirebaseAuthMiddleware())
	r.GET("/test", func(c *gin.Context) {
		c.JSON(200, gin.H{"ok": true})
	})

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusUnauthorized {
		t.Errorf("expected 401, got %d", w.Code)
	}
}

func TestFirebaseAuthMiddleware_InvalidFormat(t *testing.T) {
	r := gin.New()
	r.Use(FirebaseAuthMiddleware())
	r.GET("/test", func(c *gin.Context) {
		c.JSON(200, gin.H{"ok": true})
	})

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Authorization", "Basic abc123")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusUnauthorized {
		t.Errorf("expected 401, got %d", w.Code)
	}
}

func TestFirebaseAuthMiddleware_InvalidToken_NoCredentials(t *testing.T) {
	// Reset so we get a fresh init attempt
	ResetAuthClient()
	defer ResetAuthClient()

	r := gin.New()
	r.Use(FirebaseAuthMiddleware())
	r.GET("/test", func(c *gin.Context) {
		c.JSON(200, gin.H{"ok": true})
	})

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Authorization", "Bearer invalid-token-value")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	// Without Firebase credentials, getAuthClient returns error → 500
	// With credentials but bad token → 401
	if w.Code != http.StatusUnauthorized && w.Code != http.StatusInternalServerError {
		t.Errorf("expected 401 or 500, got %d", w.Code)
	}
}
