package service

import (
	"encoding/json"
	"fmt"
	"log"
	"sync"

	pahomqtt "github.com/eclipse/paho.mqtt.golang"
)

type MQTTService struct {
	client      pahomqtt.Client
	broker      string
	clientID    string
	username    string
	password    string
	topics      []string
	handlers    map[string]MessageHandler
	mu          sync.RWMutex
}

type MessageHandler func(topic string, payload []byte)

type TelemetryMessage struct {
	DeviceID   string                 `json:"device_id"`
	Temperature float64               `json:"temperature,omitempty"`
	Humidity    float64               `json:"humidity,omitempty"`
	Power       float64               `json:"power,omitempty"`
	Voltage     float64               `json:"voltage,omitempty"`
	Current     float64               `json:"current,omitempty"`
	Timestamp   int64                 `json:"timestamp"`
	Metrics     map[string]float64    `json:"metrics,omitempty"`
}

type StatusMessage struct {
	DeviceID string `json:"device_id"`
	Status   string `json:"status"`
	OnlineAt int64  `json:"online_at"`
}

type EventMessage struct {
	DeviceID  string                 `json:"device_id"`
	EventType string                 `json:"event_type"`
	Data      map[string]interface{} `json:"data"`
	Timestamp int64                  `json:"timestamp"`
}

func NewMQTTService(broker, clientID, username, password string, topics []string) *MQTTService {
	return &MQTTService{
		broker:   broker,
		clientID: clientID,
		username: username,
		password: password,
		topics:   topics,
		handlers: make(map[string]MessageHandler),
	}
}

func (s *MQTTService) Connect() error {
	opts := pahomqtt.NewClientOptions()
	opts.AddBroker(s.broker)
	opts.SetClientID(s.clientID)
	opts.SetUsername(s.username)
	opts.SetPassword(s.password)
	opts.SetAutoReconnect(true)
	opts.SetKeepAlive(30)

	opts.OnConnect = s.onConnect
	opts.OnConnectionLost = s.onConnectionLost

	s.client = pahomqtt.NewClient(opts)

	token := s.client.Connect()
	if token.Wait() && token.Error() != nil {
		return token.Error()
	}

	log.Println("MQTT connected to", s.broker)
	return nil
}

func (s *MQTTService) onConnect(client pahomqtt.Client) {
	log.Println("MQTT connected")
	for _, topic := range s.topics {
		if token := client.Subscribe(topic, 0, s.messageHandler); token.Wait() && token.Error() != nil {
			log.Printf("MQTT subscribe error: %v", token.Error())
		} else {
			log.Printf("MQTT subscribed to %s", topic)
		}
	}
}

func (s *MQTTService) onConnectionLost(client pahomqtt.Client, err error) {
	log.Printf("MQTT connection lost: %v", err)
}

func (s *MQTTService) messageHandler(client pahomqtt.Client, msg pahomqtt.Message) {
	topic := msg.Topic()
	payload := msg.Payload()

	log.Printf("MQTT message received: topic=%s, payload=%s", topic, string(payload))

	var telemetery TelemetryMessage
	var status StatusMessage
	var event EventMessage

	if err := json.Unmarshal(payload, &telemetery); err == nil && telemetery.DeviceID != "" {
		s.handleTelemetry(topic, telemetery)
		return
	}

	if err := json.Unmarshal(payload, &status); err == nil && status.DeviceID != "" {
		s.handleStatus(topic, status)
		return
	}

	if err := json.Unmarshal(payload, &event); err == nil && event.DeviceID != "" {
		s.handleEvent(topic, event)
		return
	}

	s.mu.RLock()
	handler, ok := s.handlers["*"]
	s.mu.RUnlock()
	if ok {
		handler(topic, payload)
	}
}

func (s *MQTTService) handleTelemetry(topic string, msg TelemetryMessage) {
	s.mu.RLock()
	handler, ok := s.handlers["telemetry"]
	s.mu.RUnlock()
	if ok {
		payload, _ := json.Marshal(msg)
		handler(topic, payload)
	}
}

func (s *MQTTService) handleStatus(topic string, msg StatusMessage) {
	s.mu.RLock()
	handler, ok := s.handlers["status"]
	s.mu.RUnlock()
	if ok {
		payload, _ := json.Marshal(msg)
		handler(topic, payload)
	}
}

func (s *MQTTService) handleEvent(topic string, msg EventMessage) {
	s.mu.RLock()
	handler, ok := s.handlers["event"]
	s.mu.RUnlock()
	if ok {
		payload, _ := json.Marshal(msg)
		handler(topic, payload)
	}
}

func (s *MQTTService) PublishControl(deviceID string, payload []byte) error {
	topic := fmt.Sprintf("device/%s/control", deviceID)

	if s.client == nil || !s.client.IsConnected() {
		return fmt.Errorf("mqtt client not connected")
	}

	token := s.client.Publish(topic, 0, false, payload)
	if token.Wait() && token.Error() != nil {
		return token.Error()
	}

	log.Printf("MQTT published control command to %s", topic)
	return nil
}

func (s *MQTTService) PublishUpgradeNotification(deviceID uint, payload map[string]interface{}) error {
	topic := fmt.Sprintf("device/%d/upgrade", deviceID)

	payloadBytes, err := json.Marshal(payload)
	if err != nil {
		return err
	}

	if s.client == nil || !s.client.IsConnected() {
		return fmt.Errorf("mqtt client not connected")
	}

	token := s.client.Publish(topic, 0, false, payloadBytes)
	if token.Wait() && token.Error() != nil {
		return token.Error()
	}

	return nil
}

func (s *MQTTService) Subscribe(handler MessageHandler, topicType string) {
	s.mu.Lock()
	s.handlers[topicType] = handler
	s.mu.Unlock()
}

func (s *MQTTService) Disconnect() {
	if s.client != nil && s.client.IsConnected() {
		s.client.Disconnect(3000)
	}
}

func (s *MQTTService) IsConnected() bool {
	return s.client != nil && s.client.IsConnected()
}
