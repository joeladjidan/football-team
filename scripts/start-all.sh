#!/usr/bin/env bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${1:-dev}"
# allow passing frontend port as second arg or env var FRONTEND_PORT
FRONTEND_PORT="${2:-${FRONTEND_PORT:-4200}}"

echo "Starting backend and frontend with profile='$PROFILE' and frontend port='$FRONTEND_PORT'"

# helper: find and kill process listening on a TCP port (best-effort)
kill_by_port() {
  local PORT=$1
  if command -v lsof >/dev/null 2>&1; then
    PIDS=$(lsof -ti tcp:"$PORT" || true)
  elif command -v ss >/dev/null 2>&1; then
    PIDS=$(ss -ltnp 2>/dev/null | awk -v p=":$PORT" '$4~p { gsub(/.*pid=/,"",$0); gsub(/,.*$/,"",$0); print $NF }' || true)
  elif command -v fuser >/dev/null 2>&1; then
    PIDS=$(fuser "$PORT"/tcp 2>/dev/null || true)
  else
    PIDS=""
  fi
  if [ -n "$PIDS" ]; then
    echo "Killing processes on port $PORT: $PIDS"
    for pid in $PIDS; do
      # try graceful then force
      kill "$pid" 2>/dev/null || true
      sleep 1
      kill -9 "$pid" 2>/dev/null || true
    done
  fi
}

# Start backend in background
(
  cd "$ROOT_DIR/backend"
  mvn -Dspring-boot.run.profiles="$PROFILE" spring-boot:run
) &
BACKEND_PID=$!

# Start frontend in background
(
  cd "$ROOT_DIR/frontend"
  export PROFILE=$PROFILE
  # if port in use, try to kill interfering process (best-effort)
  if [ -n "$FRONTEND_PORT" ]; then
    kill_by_port "$FRONTEND_PORT"
  fi
  if [ -d node_modules ]; then
    npm start -- --port=$FRONTEND_PORT
  else
    npm install
    npm start -- --port=$FRONTEND_PORT
  fi
) &
FRONTEND_PID=$!

echo "Backend PID: $BACKEND_PID, Frontend PID: $FRONTEND_PID"
wait
