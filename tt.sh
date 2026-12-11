#!/usr/bin/env bash

set -uo pipefail

OUTPUT_DIR="$HOME/Videos/TikTok"

# Network settings
SOCKET_TIMEOUT=60
DOWNLOAD_RETRIES=5
EXTRACTOR_RETRIES=5
FRAGMENT_RETRIES=10
REQUEST_DELAY=2
RETRY_SLEEP="exp=5:60"

check_dependencies() {
    local missing=()

    for cmd in yt-dlp ffmpeg ffprobe; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing+=("$cmd")
        fi
    done

    if (("${#missing[@]}" > 0)); then
        echo "[ERROR] Missing dependencies: ${missing[*]}"
        echo "Install yt-dlp and ffmpeg before running this script."
        return 1
    fi

    return 0
}

run_download() {
    local mode="$1"
    local url="$2"
    shift 2

    echo
    echo "[INFO] Starting $mode download..."
    echo "[INFO] Output directory: $OUTPUT_DIR"
    echo "[INFO] Network timeout: $SOCKET_TIMEOUT seconds"
    echo "[INFO] Download retries: $DOWNLOAD_RETRIES"
    echo "[INFO] Request delay: $REQUEST_DELAY seconds"
    echo "[INFO] Retry delay: exponential, 5 to 60 seconds"
    echo

    if yt-dlp \
        --socket-timeout "$SOCKET_TIMEOUT" \
        --retries "$DOWNLOAD_RETRIES" \
        --extractor-retries "$EXTRACTOR_RETRIES" \
        --fragment-retries "$FRAGMENT_RETRIES" \
        --retry-sleep "http:$RETRY_SLEEP" \
        --retry-sleep "extractor:$RETRY_SLEEP" \
        --retry-sleep "fragment:$RETRY_SLEEP" \
        --sleep-requests "$REQUEST_DELAY" \
        "$@" \
        "$url"; then
        echo
        echo "[SUCCESS] Download completed."
        echo "[INFO] Saved to: $OUTPUT_DIR"
        return 0
    else
        local status=$?
        echo
        echo "[ERROR] Download failed with exit code $status."

        echo "[INFO] Possible causes:"
        echo "  - TikTok did not respond before the timeout."
        echo "  - TikTok temporarily limited requests from your connection."
        echo "  - Your network or DNS connection is unstable."
        echo
        echo "[INFO] Wait a few minutes before trying the same URL again."
        echo "[INFO] Repeated retries cannot fix a connection that remains blocked or unreachable."
        return "$status"
    fi
}

download_video() {
    local url

    read -r -p "Paste TikTok URL: " url
    [[ -z "$url" ]] && return 0

    mkdir -p "$OUTPUT_DIR" || {
        echo "[ERROR] Could not create output directory."
        return 1
    }

    run_download "video" "$url" \
        --format "bv*+ba/b" \
        --merge-output-format mp4 \
        --remux-video mp4 \
        --output "$OUTPUT_DIR/%(title).150B.%(ext)s"
}

download_audio() {
    local url

    read -r -p "Paste TikTok URL: " url
    [[ -z "$url" ]] && return 0

    mkdir -p "$OUTPUT_DIR" || {
        echo "[ERROR] Could not create output directory."
        return 1
    }

    run_download "audio" "$url" \
        --extract-audio \
        --audio-format mp3 \
        --audio-quality 0 \
        --output "$OUTPUT_DIR/%(title).150B.%(ext)s"
}

change_output_dir() {
    local new_dir

    read -r -p "Custom output directory [$OUTPUT_DIR]: " new_dir

    if [[ -n "$new_dir" ]]; then
        new_dir="${new_dir/#\~/$HOME}"
        if mkdir -p "$new_dir"; then
            OUTPUT_DIR="$new_dir"
            echo "[INFO] Output directory set to: $OUTPUT_DIR"
        else
            echo "[ERROR] Could not create output directory."
            return 1
        fi
    fi
}

pause() {
    echo
    read -r -p "Press Enter to continue..." _
}

main() {
    if ! check_dependencies; then
        exit 1
    fi

    while true; do
        clear
        echo "================================"
        echo "        TIKTOK DOWNLOADER"
        echo "================================"
        echo
        echo "Output directory: $OUTPUT_DIR"
        echo
        echo "Select download mode:"
        echo
        echo " [1] Download Video (Best Quality)"
        echo " [2] Download Audio (MP3)"
        echo " [3] Custom Output Directory"
        echo " [0] Exit"
        echo

        read -r -p "Choose an option: " choice

        case "$choice" in
            1)
                download_video || true
                pause
                ;;
            2)
                download_audio || true
                pause
                ;;
            3)
                change_output_dir || true
                pause
                ;;
            0)
                echo "Goodbye!"
                exit 0
                ;;
            *)
                echo "[ERROR] Invalid option."
                pause
                ;;
        esac
    done
}

main "$@"
