#!/usr/bin/env bash

# Example:
# - local_workspace_path = "/path/to/Workspace?!"
# - dev_container_name   = "path_to_workspace"

local_workspace_path="$1"

if [[ -z $local_workspace_path ]]; then
	echo "Usage: $0 <local_workspace_folder>"
	exit 1
fi

# DevContainer Names must consist only of lowercase alphanumeric
# Strip the leading slash / once
trimmed_workspace_path="${local_workspace_path#/}"

# Append the container type to let separate container types coexist
dev_container_name="${trimmed_workspace_path}"

# Characters, hyphens, and underscores as well as start with a letter or numbering slashes with underscores
dev_container_name="${dev_container_name//\//_}"

# Convert to lowercase
dev_container_name=$(echo "$dev_container_name" | tr '[:upper:]' '[:lower:]')

# Remove all characters except lowercase alphanumeric, hyphen, and underscore
dev_container_name=$(echo "$dev_container_name" | sed 's/[^a-z0-9_-]//g')

# Ensure the name starts with a letter or number (strip leading invalid characters)
dev_container_name=$(echo "$dev_container_name" | sed 's/^[^a-z0-9]*//')

echo "Sanitized workspace_container path: $dev_container_name"

# Export COMPOSE_PROJECT_NAME to .env for use in docker-compose
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "COMPOSE_PROJECT_NAME=$dev_container_name" >"${SCRIPT_DIR}/.env"
