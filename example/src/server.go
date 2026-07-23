package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
)

func main() {
	port := os.Getenv("PORT")
	dbURL := os.Getenv("DATABASE_URL")
	apiKey := os.Getenv("API_KEY")

	if dbURL == "" {
		log.Fatal("DATABASE_URL is required")
	}

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "Server running on port %s", port)
	})

	log.Printf("Starting server with key: %s", apiKey)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}
