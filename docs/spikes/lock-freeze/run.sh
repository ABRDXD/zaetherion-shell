#!/bin/bash
# run.sh MODE : lock the nested Hyprland (tools/nested_hypr.py start) with shell.qml while recording its ZTEST output.
# MODE before = freeze then lock; inside = capture from inside the lock. NEED=1 waits only for the drawing output.
# Recordings go to $OUT/MODE (default $XDG_RUNTIME_DIR/lock-freeze); read them with frames.py.
set -u
mode=$1; here=$(dirname "$(readlink -f "$0")")
out=${OUT:-$XDG_RUNTIME_DIR/lock-freeze}/$mode; rm -rf "$out"; mkdir -p "$out"
st=$XDG_RUNTIME_DIR/zaetherion/nested.json
sig=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["sig"])' "$st")
way=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["wayland"])' "$st")
E="env -u DISPLAY WAYLAND_DISPLAY=$way HYPRLAND_INSTANCE_SIGNATURE=$sig"
$E wf-recorder -y -o ZTEST -r 60 -c libx264rgb -f "$out/rec.mkv" >"$out/rec.log" 2>&1 &
rec=$!
sleep 1  # scale: let the recorder take its first frames
$E QT_QPA_PLATFORM=wayland ZT_MODE=$mode ZT_NEED=${NEED:-} quickshell -p "$here/shell.qml" >"$out/qs.log" 2>&1
sleep 0.5  # scale: record the unlocked desktop for a moment
kill -INT $rec; wait $rec
grep -E 'SPIKE|WARN|rror' "$out/qs.log"
echo "$out"
