package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestGetenvDefault(t *testing.T) {
	if got := getenv("HELLO_TEST_UNSET", "fallback"); got != "fallback" {
		t.Fatalf("getenv default = %q, want %q", got, "fallback")
	}
}

func TestMain(m *testing.M) {
	routes("test-host", "")
	m.Run()
}

func TestHealthz(t *testing.T) {
	rec := httptest.NewRecorder()
	http.DefaultServeMux.ServeHTTP(rec, httptest.NewRequest("GET", "/healthz", nil))
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "ok") {
		t.Fatalf("/healthz = %d %q", rec.Code, rec.Body.String())
	}
}
