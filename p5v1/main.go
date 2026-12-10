// hello: a tiny web app for the practice lab, used in the container and Kubernetes lessons.
//
//	GET /         "hello from <host>, version <v>" (plus GREETING, if set)
//	GET /healthz  liveness: 200 while the process is running
//	GET /ready    readiness: 200 when ready, 503 when FAIL_READY=1
//	GET /burn?ms= burns CPU for that many milliseconds (for autoscaling demos)
//
// Settings (environment): PORT (8080), GREETING, FAIL_READY, SECRET_FILE (logs only the length of the secret).
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
	"time"
)

var version = "dev" // set at build time: -ldflags "-X main.version=1.0"

func main() {
	host, _ := os.Hostname()
	port := getenv("PORT", "8080")
	greeting := os.Getenv("GREETING")
	if f := os.Getenv("SECRET_FILE"); f != "" {
		if b, err := os.ReadFile(f); err == nil {
			log.Printf("loaded secret from %s (%d characters)", f, len(b))
		} else {
			log.Printf("could not read secret: %v", err)
		}
	}
	routes(host, greeting)
	log.Printf("hello version %s listening on :%s", version, port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}

// routes registers the HTTP handlers (separate from main, so tests can use them).
func routes(host, greeting string) {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		msg := fmt.Sprintf("hello from %s, version %s", host, version) // greeting below
		if greeting != "" {
			msg += " · " + greeting
		}
		fmt.Fprintln(w, msg)
		log.Printf("%s %s %s", r.RemoteAddr, r.Method, r.URL.Path)
	})
	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) { fmt.Fprintln(w, "ok") })
	http.HandleFunc("/ready", func(w http.ResponseWriter, r *http.Request) {
		if os.Getenv("FAIL_READY") == "1" {
			http.Error(w, "not ready", http.StatusServiceUnavailable)
			return
		}
		fmt.Fprintln(w, "ready")
	})
	http.HandleFunc("/burn", func(w http.ResponseWriter, r *http.Request) {
		ms, _ := strconv.Atoi(r.URL.Query().Get("ms"))
		if ms <= 0 || ms > 2000 {
			ms = 100
		}
		end, n := time.Now().Add(time.Duration(ms)*time.Millisecond), 0
		for time.Now().Before(end) {
			n++
		}
		fmt.Fprintf(w, "burned %d ms\n", ms)
	})
}

func getenv(k, def string) string {
	if v := os.Getenv(k); v != "" {
		return v
	}
	return def
}
