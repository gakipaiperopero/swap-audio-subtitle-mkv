#!/usr/bin/env bash
set -euo pipefail

MKA=""
if command -v mkvmerge &>/dev/null; then
    MKA="mkvmerge"
elif [[ -x "/usr/bin/mkvmerge" ]]; then
    MKA="/usr/bin/mkvmerge"
elif [[ -x "/usr/local/bin/mkvmerge" ]]; then
    MKA="/usr/local/bin/mkvmerge"
fi

if [[ -z "$MKA" ]]; then
    echo "mkvmerge not found. Install mkvtoolnix (e.g. sudo apt install mkvtoolnix)." >&2
    exit 1
fi
echo "Using: $MKA"

shopt -s nullglob
FILES=(*.mkv)
TOTAL=${#FILES[@]}

if [[ "$TOTAL" -eq 0 ]]; then
    echo "No MKV files found." >&2
    exit 1
fi

NUM=0
for FILE in "${FILES[@]}"; do
    ((NUM++))
    TMPFILE="${FILE%.mkv}.tmp.mkv"
    TRACKINFO="${FILE%.mkv}.trackinfo"

    echo "[$NUM/$TOTAL] Processing: $FILE"

    "$MKA" -i "$FILE" > "$TRACKINFO" 2>&1

    VID_IDS=()
    AUD_IDS=()
    SUB_IDS=()

    while IFS= read -r line; do
        track_id=$(echo "$line" | sed -n 's/.*Track ID \([0-9]*\): video.*/\1/p')
        [[ -n "$track_id" ]] && VID_IDS+=("$track_id")
    done < "$TRACKINFO"

    while IFS= read -r line; do
        track_id=$(echo "$line" | sed -n 's/.*Track ID \([0-9]*\): audio.*/\1/p')
        [[ -n "$track_id" ]] && AUD_IDS+=("$track_id")
    done < "$TRACKINFO"

    while IFS= read -r line; do
        track_id=$(echo "$line" | sed -n 's/.*Track ID \([0-9]*\): subtitles.*/\1/p')
        [[ -n "$track_id" ]] && SUB_IDS+=("$track_id")
    done < "$TRACKINFO"

    rm -f "$TRACKINFO"

    ORDER=""
    for id in "${VID_IDS[@]}"; do
        ORDER="${ORDER:+$ORDER,}0:$id"
    done
    for id in "${AUD_IDS[@]}"; do
        ORDER="${ORDER:+$ORDER,}0:$id"
    done
    for ((i = ${#SUB_IDS[@]} - 1; i >= 0; i--)); do
        ORDER="${ORDER:+$ORDER,}0:${SUB_IDS[$i]}"
    done

    echo "       Track order: $ORDER"
    if "$MKA" -o "$TMPFILE" --track-order "$ORDER" "$FILE"; then
        mv -f "$TMPFILE" "$FILE"
        echo "       Done."
    else
        echo "       ERROR: mkvmerge failed." >&2
        rm -f "$TMPFILE"
        exit 1
    fi
done
