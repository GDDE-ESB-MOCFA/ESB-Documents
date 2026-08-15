#!/usr/bin/env bash

# random-string.sh
#
# Usage:
#   ./random-string.sh 32

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <length>"
  exit 1
fi

LENGTH="$1"

if ! [[ "$LENGTH" =~ ^[0-9]+$ ]]; then
  echo "Length must be a number"
  exit 1
fi

openssl rand -base64 $((LENGTH * 2)) \
  | tr -dc 'A-Za-z0-9' \
  | head -c "$LENGTH"

echo