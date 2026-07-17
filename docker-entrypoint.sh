#!/bin/sh
set -eu

mkdir -p /app/data /app/.boss_profile

# Keep the browser in the same container as the FastAPI process because the
# application controls Playwright in-process. noVNC is intentionally password-
# free; docker-compose binds it to 127.0.0.1 by default.
Xvfb "${DISPLAY}" -screen 0 "${XVFB_SCREEN:-1280x800x24}" -ac -nolisten tcp &

display_number="${DISPLAY#:}"
attempt=0
while [ ! -S "/tmp/.X11-unix/X${display_number}" ]; do
    attempt=$((attempt + 1))
    if [ "${attempt}" -ge 100 ]; then
        echo "Xvfb did not become ready on ${DISPLAY}" >&2
        exit 1
    fi
    sleep 0.1
done

openbox >/tmp/openbox.log 2>&1 &
x11vnc -display "${DISPLAY}" -forever -shared -noxdamage -rfbport 5900 -nopw -quiet &
websockify --web=/usr/share/novnc/ 6080 localhost:5900 &

exec "$@"
