// Package env loads environment variables from a .env file using only
// the Go standard library.
package env

import (
	"bufio"
	"log"
	"os"
	"strings"
)

// LoadFile reads a .env file and sets any variables that are not already
// set in the environment. Lines starting with # and blank lines are skipped.
func LoadFile(path string) {
	f, err := os.Open(path)
	if err != nil {
		if os.IsNotExist(err) {
			log.Printf("No %s file found, using existing environment", path)
			return
		}
		log.Printf("Warning: could not open %s: %v", path, err)
		return
	}
	defer f.Close()

	scanner := bufio.NewScanner(f)
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}

		key, value, ok := strings.Cut(line, "=")
		if !ok {
			continue
		}

		key = strings.TrimSpace(key)
		value = strings.TrimSpace(value)

		// Remove surrounding quotes if present
		if len(value) >= 2 {
			if (value[0] == '"' && value[len(value)-1] == '"') ||
				(value[0] == '\'' && value[len(value)-1] == '\'') {
				value = value[1 : len(value)-1]
			}
		}

		// Don't override existing env vars
		if os.Getenv(key) == "" {
			os.Setenv(key, value)
		}
	}

	if err := scanner.Err(); err != nil {
		log.Printf("Warning: error reading %s: %v", path, err)
	}

	log.Printf("Loaded environment from %s", path)
}
