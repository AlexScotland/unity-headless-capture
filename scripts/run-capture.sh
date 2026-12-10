#!/bin/bash
# Headless play-mode capture for a Unity project that carries the skill's
# AgentAutoPlayBootstrap template (copy templates/AgentAutoPlayBootstrap.cs into
# <project>/Assets/Editor/ once). Usage: run-capture.sh <project-dir> [record-seconds=15] [display=:99]
set -u
PROJ=${1:?project dir}; DUR=${2:-15}; DISP=${3:-:99}
ED=${UNITY_EDITOR_DIR:-/workspace/unity/editor}
LOG=/tmp/unity-capture-$(date +%s).log
pgrep -x Unity >/dev/null && { echo "an editor is already running; serialize captures (project lock)"; exit 1; }
rm -f "$PROJ/Temp/UnityLockfile"*
pgrep -f "Xvfb $DISP" >/dev/null || { nohup Xvfb $DISP -screen 0 1280x720x24 >/tmp/xvfb.log 2>&1 & sleep 2; }
cd "$PROJ" && AGENT_AUTOCAPTURE=1 AGENT_AUTOCAPTURE_START_DELAY_S=10 AGENT_AUTOCAPTURE_DURATION_S=$DUR DISPLAY=$DISP \
  nohup "$ED/Editor/Unity" -projectPath "$PROJ" -logFile "$LOG" >/tmp/unity-capture-stdout.log 2>&1 &
echo "editor launched; log $LOG"
# click through the root warning dialog (top-left of a 1280x720 Xvfb screen)
sleep 18; export DISPLAY=$DISP
xdotool mousemove 123 63 click 1; sleep 8; xdotool mousemove 123 63 click 1
echo "wait for '[CaptureTool] Recording stopped' in $LOG, then frames are in $PROJ/Captures/<session>/"
