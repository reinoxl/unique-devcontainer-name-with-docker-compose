#!/usr/bin/env bash

# Example:
# - local_workspace_path = "/path/to/Workspace?!"
# - dev_container_name   = "path_to_workspace"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to sanitize the workspace path into a valid dev container name
sanitize_dev_container_name() {
  local input_path="$1"
  # Strip the leading slash / once
  local name="${input_path#/}"
  # Replace slashes with underscores
  name="${name//\//_}"
  # Convert to lowercase
  name=$(echo "$name" | tr '[:upper:]' '[:lower:]')
  # Remove all characters except lowercase alphanumeric, hyphen, and underscore
  name=$(echo "$name" | sed 's/[^a-z0-9_-]//g')
  # Ensure the name starts with a letter or number (strip leading invalid characters)
  name=$(echo "$name" | sed 's/^[^a-z0-9]*//')
  echo "$name"
}

# Function to upsert COMPOSE_PROJECT_NAME in the .env file
upsert_compose_project_name() {
  local env_file="$1"
  local dev_container_name="$2"
  local project_name_line="COMPOSE_PROJECT_NAME=$dev_container_name"
  if [[ -f "$env_file" ]]; then
    tmp_file=$(mktemp "${env_file}.XXX") || exit 1
    cp -p "$env_file" "$tmp_file" || exit 1
    if ! awk -v project_name_line="$project_name_line" '
            BEGIN { wrote_project_name = 0 }
            /^COMPOSE_PROJECT_NAME=/ {
                if (!wrote_project_name) {
                    print project_name_line
                    wrote_project_name = 1
                }
                next
            }
            { print }
            END {
                if (!wrote_project_name) {
                    print project_name_line
                }
            }
        ' "$env_file" >"$tmp_file"; then
      rm -f "$tmp_file"
      exit 1
    fi
    mv "$tmp_file" "$env_file"
  else
    echo "$project_name_line" >"$env_file"
  fi
}

local_workspace_path="$1"

if [[ -z $local_workspace_path ]]; then
  echo "Usage: $0 <local_workspace_folder>"
  exit 1
fi

# Sanitize the workspace path to create a valid dev container name
dev_container_name="$(sanitize_dev_container_name "$local_workspace_path")"
echo "Sanitized workspace_container path: $dev_container_name"

# Upsert COMPOSE_PROJECT_NAME in the .env file
env_file="${SCRIPT_DIR}/.env"
upsert_compose_project_name "$env_file" "$dev_container_name"
echo "Updated $env_file with COMPOSE_PROJECT_NAME=$dev_container_name"
