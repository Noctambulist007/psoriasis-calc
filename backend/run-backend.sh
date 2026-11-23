#!/usr/bin/env bash

# ==============================================================================
# Psoriasis Calc Backend - Background Daemon Manager
# Runs Node.js completely detached from SSH terminal sessions (CloudLinux LVE Immune)
# ==============================================================================

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

PID_FILE="$DIR/backend.pid"
LOG_FILE="$DIR/backend.log"

export NODE_OPTIONS="--max-old-space-size=256"
export UV_THREADPOOL_SIZE=2
export NODE_ENV="production"

case "$1" in
  start)
    if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
      echo "[SUCCESS] Backend is already running with PID $(cat "$PID_FILE")"
      exit 0
    fi

    # Stop a stale instance of THIS app only (never pkill every node process on the account)
    if [ -f "$PID_FILE" ]; then
      kill $(cat "$PID_FILE") 2>/dev/null
      rm -f "$PID_FILE"
      sleep 2
    fi
    
    echo "[INFO] Starting backend detached from SSH session..."
    
    if command -v setsid >/dev/null 2>&1; then
      setsid nohup node "$DIR/start.js" >> "$LOG_FILE" 2>&1 &
    else
      nohup node "$DIR/start.js" >> "$LOG_FILE" 2>&1 &
    fi

    PID=$!
    echo $PID > "$PID_FILE"
    disown $PID 2>/dev/null

    sleep 3
    if kill -0 $PID 2>/dev/null; then
      echo "[SUCCESS] Backend started successfully (PID: $PID)"
      echo "[INFO] Logs written to: $LOG_FILE"
    else
      echo "[ERROR] Backend process exited immediately after launch!"
      echo "------------------- LAST 20 LOG LINES -------------------"
      tail -n 20 "$LOG_FILE" 2>/dev/null
      echo "---------------------------------------------------------"
      rm -f "$PID_FILE"
      exit 1
    fi
    ;;
  pm2)
    echo "[INFO] Starting backend via PM2 Process Manager..."
    npx pm2 start ecosystem.config.js
    npx pm2 save 2>/dev/null
    echo "[SUCCESS] Backend managed by PM2."
    ;;
  stop)
    if command -v npx >/dev/null 2>&1 && npx pm2 status psoriasis-calc-backend >/dev/null 2>&1; then
      npx pm2 stop psoriasis-calc-backend 2>/dev/null
    fi
    if [ -f "$PID_FILE" ]; then
      PID=$(cat "$PID_FILE")
      echo "[INFO] Stopping backend process PID $PID..."
      kill $PID 2>/dev/null
      # Wait up to 12s for graceful shutdown, then force
      for i in $(seq 1 12); do kill -0 $PID 2>/dev/null || break; sleep 1; done
      kill -0 $PID 2>/dev/null && kill -9 $PID 2>/dev/null
      rm -f "$PID_FILE"
      echo "[SUCCESS] Backend stopped."
    else
      echo "[INFO] PID file not found. Attempting pkill..."
      pkill -f "node $DIR/start.js" 2>/dev/null
      pkill -f "node.*$DIR/dist/src/main.js" 2>/dev/null
      echo "[SUCCESS] Stopped any matching node processes."
    fi
    ;;
  restart)
    $0 stop
    sleep 2
    $0 start
    ;;
  status)
    if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
      PID=$(cat "$PID_FILE")
      echo "[STATUS] Backend is RUNNING (PID: $PID)"
    else
      echo "[STATUS] Backend is STOPPED"
      if [ -f "$LOG_FILE" ]; then
        echo "------------------- LAST 10 LOG LINES -------------------"
        tail -n 10 "$LOG_FILE" 2>/dev/null
        echo "---------------------------------------------------------"
      fi
    fi
    ;;
  *)
    echo "Usage: $0 {start|pm2|stop|restart|status}"
    exit 1
    ;;
esac
