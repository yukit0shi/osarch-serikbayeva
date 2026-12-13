#!/usr/bin/env bash
set -euo pipefail


if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <level>" >&2
    exit 1
fi

if [[ ! "$1" =~ ^[0-9]+$ ]]; then
    echo "Error: level must be a non-negative integer." >&2
    exit 1
fi

level="$1"

if (( level < 0 || level > 12 )); then
    echo "Error: level must be between 0 and 12." >&2
    exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
