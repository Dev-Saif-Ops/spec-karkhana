#!/usr/bin/env bash
# Checks the tools Karkhana needs. Changes nothing and installs nothing.
# Last line is either "READY" or "MISSING: <tools>" so Claude can read it.
set -uo pipefail

missing=""
os="$(uname -s)"

hint() {
  case "$1:$os" in
    docker:Darwin) echo "Install OrbStack (https://orbstack.dev) or Docker Desktop (https://docs.docker.com/desktop/)" ;;
    docker:*)      echo "Install Docker: https://docs.docker.com/engine/install/" ;;
    bun:Darwin)    echo "brew install oven-sh/bun/bun   (or see https://bun.sh)" ;;
    bun:*)         echo "See https://bun.sh for the install command" ;;
    node:Darwin)   echo "brew install node   (or download from https://nodejs.org)" ;;
    node:*)        echo "Download from https://nodejs.org" ;;
    git:Darwin)    echo "xcode-select --install   (or brew install git)" ;;
    git:*)         echo "Install git with your system package manager" ;;
    ffmpeg:Darwin) echo "brew install ffmpeg   (optional: without it demo videos are saved as .webm)" ;;
    ffmpeg:*)      echo "Install ffmpeg with your package manager (optional)" ;;
  esac
}

row() { printf '%-8s %-8s %s\n' "$1" "$2" "$3"; }

check() {
  local name="$1" optional="${2:-}"
  if command -v "$name" >/dev/null 2>&1; then
    local v
    case "$name" in
      ffmpeg) v="$(ffmpeg -version 2>/dev/null | head -n 1 | awk '{print $3}')" ;;
      *)      v="$("$name" --version 2>/dev/null | head -n 1)" ;;
    esac
    row "$name" "OK" "$v"
  else
    if [ -n "$optional" ]; then
      row "$name" "OPTIONAL" "$(hint "$name")"
    else
      row "$name" "MISSING" "$(hint "$name")"
      missing="$missing $name"
    fi
  fi
}

echo "Karkhana computer check"
echo "Needed from the first build (v1); setup and the spec do not need them."
echo
row "TOOL" "STATUS" "DETAILS"
check docker
if command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then
    row "" "" "Docker is running"
  else
    row "" "STOPPED" "Docker is installed but not running. Open OrbStack or Docker Desktop."
    missing="$missing docker-running"
  fi
fi
check bun
check node
check git
check ffmpeg optional
echo

if [ -z "$missing" ]; then
  echo "READY"
else
  echo "MISSING:$missing"
fi
