#!/usr/bin/env bash
# Toggle Parakeet dictation: 1st press records, 2nd press transcribes + types.
# Wayland-native (wtype). First run auto-downloads the model + venv.
set -uo pipefail
umask 077

SELF="$(readlink -f "$0")"; DIR="$(dirname "$SELF")"
SHARE="$HOME/.local/share/parakeet-dictation"
MODEL_DIR="$SHARE/sherpa-model"; VENV="$SHARE/venv"
STATE="$HOME/.local/state/parakeet-dictation"; mkdir -p "$STATE"
WAV="$STATE/recording.wav"; RECPID="$STATE/recorder.pid"

notify() { notify-send -i audio-input-microphone-symbolic -t 2000 "Dictation" "$1" 2>/dev/null || true; }

exec 9>"$STATE/toggle.lock"
flock -n 9 || exit 0
recorder_running() {
    local comm
    [[ "$1" =~ ^[1-9][0-9]*$ ]] || return 1
    read -r comm < "/proc/$1/comm" 2>/dev/null || return 1
    case "$comm" in pw-record|parecord|arecord) return 0 ;; *) return 1 ;; esac
}
if [[ -f "$STATE/live-recorder.pid" ]] && recorder_running "$(cat "$STATE/live-recorder.pid")" 2>/dev/null; then
    notify "Stop live dictation before starting batch recording"
    exit 0
fi

if ! flock -n "$STATE/live-processing.lock" true; then
    notify "Finishing the previous live transcription"
    exit 0
fi

# ── First-run setup ────────────────────────────────────────────
if [ ! -f "$MODEL_DIR/encoder.int8.onnx" ] || [ ! -x "$VENV/bin/python" ]; then
    notify "Setting up (first run, ~480 MB)…"
    "$DIR/setup-dictation.sh" || { notify "Setup failed"; exit 1; }
fi

# ── Clear stale recorder state ─────────────────────────────────
if [ -f "$RECPID" ]; then
    p="$(cat "$RECPID" 2>/dev/null || true)"
    if [ -z "$p" ] || ! recorder_running "$p" 2>/dev/null; then rm -f "$RECPID" "$WAV"; fi
fi

if [ -f "$RECPID" ] && kill -0 "$(cat "$RECPID")" 2>/dev/null; then
    # ── Stop → transcribe → type ──
    pid="$(cat "$RECPID")"
    kill -TERM "$pid" 2>/dev/null || true
    for _ in $(seq 1 30); do kill -0 "$pid" 2>/dev/null || break; sleep 0.1; done
    rm -f "$RECPID"
    if [[ ! -s "$WAV" ]] || (( $(stat -c %s "$WAV") <= 44 )); then
        notify "No microphone audio captured"
        exit 1
    fi

    notify-send -i audio-input-microphone-symbolic -t 5000 "Dictation" "Transcribing with local Parakeet…" 2>/dev/null || true
    error_log="$STATE/transcribe.err"
    status=0
    TEXT="$("$VENV/bin/python" "$DIR/transcribe.py" "$MODEL_DIR" "$WAV" 2>"$error_log")" || status=$?

    if (( status > 1 )) || { (( status != 0 )) && [[ -s "$error_log" ]]; }; then
        notify "Parakeet failed. See ~/.local/state/parakeet-dictation/transcribe.err"
        exit 1
    elif [[ -n "$TEXT" ]]; then
        if command -v wtype >/dev/null 2>&1; then
            if ! wtype -- "$TEXT" 2>"$STATE/type.err"; then
                notify "Transcribed, but could not type into the focused app"
                exit 1
            fi
            notify "Dictation typed"
        else
            if ! printf '%s' "$TEXT" | wl-copy; then
                notify "Transcribed, but could not copy to the clipboard"
                exit 1
            fi
            notify "Dictation copied to clipboard"
        fi
    else
        notify "Parakeet heard no recognizable speech"
    fi
else
    # ── Start recording ──
    # pw-record ships with PipeWire's CLI tools, which are NOT installed on
    # atlas — dictation silently never recorded because of it. parecord (the
    # PulseAudio-compatible client, served by PipeWire) and arecord both work,
    # and both finalise the WAV header when interrupted with SIGINT.
    REC=()
    if command -v pw-record >/dev/null 2>&1; then
        REC=(pw-record --rate 16000 --channels 1 --format s16 "$WAV")
    elif command -v parecord >/dev/null 2>&1; then
        REC=(parecord --latency-msec=100 --file-format=wav --rate=16000 --channels=1 --format=s16le "$WAV")
    elif command -v arecord >/dev/null 2>&1; then
        REC=(arecord -q -f S16_LE -r 16000 -c 1 -t wav "$WAV")
    else
        notify "No recorder found (need parecord, arecord or pw-record)"
        exit 1
    fi
    "${REC[@]}" 9>&- </dev/null >"$STATE/rec.out" 2>"$STATE/rec.err" &
    echo $! > "$RECPID"
    notify "Listening…"
fi
