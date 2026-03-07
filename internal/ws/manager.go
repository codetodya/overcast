package ws

import (
	"net/http"
	"sync"

	"github.com/gin-gonic/gin"
	"github.com/gorilla/websocket"
)

var upgrader = websocket.Upgrader{
	ReadBufferSize:  1024,
	WriteBufferSize: 1024,
	CheckOrigin: func(r *http.Request) bool {
		return true // TODO: restrict in production
	},
}

// Manager holds all per-match hubs.
var (
	hubs   = make(map[string]*Hub)
	hubsMu sync.Mutex
)

func GetOrCreateHub(matchID string) *Hub {
	hubsMu.Lock()
	defer hubsMu.Unlock()

	if hub, exists := hubs[matchID]; exists {
		return hub
	}
	hub := NewHub(matchID)
	hubs[matchID] = hub
	go hub.Run()
	return hub
}

func HandleWebSocket(c *gin.Context) {
	matchID := c.Param("matchId")
	if matchID == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "matchId required"})
		return
	}

	userID, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
		return
	}

	conn, err := upgrader.Upgrade(c.Writer, c.Request, nil)
	if err != nil {
		return
	}

	hub := GetOrCreateHub(matchID)
	client := NewClient(hub, conn, userID.(string))
	hub.register <- client

	go client.WritePump()
	go client.ReadPump()
}
