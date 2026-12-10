# shellcheck shell=bash
# Copy to env.sh and fill in your lab's values. Never commit real passwords.
export SOURCE_DSN="postgresql://postgres:CHANGE_ME@<postgres-service-ip>:5432/postgres"
export TARGET_DSN="postgresql://postgres:CHANGE_ME@<postgres-service-ip>:5432/analytics"
