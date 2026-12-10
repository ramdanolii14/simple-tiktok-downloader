#!/usr/bin/env bash

set -Eeuo pipefail

OUTPUT_DIR="$HOME/Videos/TikTok"

check_dependencies() {
    local missing=()

    for cmd in yt-dlp ffmpeg ffprobe; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing+=("$cmd")
        fi
    done

    if (("${#missing[@]}" > 0)); then
        echo "Missing dependencies: ${missing[*]}"
        echo "Please install yt-dlp and ffmpeg first."
        exit 1
    fi
}

download_video() {
    local url

    read -r -p "TikTok URL: " url
    [[ -z "$url" ]] && return

    mkdir -p "$OUTPUT_DIR"

    yt-dlp \
        --format "bv*+ba/b" \
        --merge-output-format mp4 \
        --remux-video mp4 \
        --output "$OUTPUT_DIR/%(title).150B.%(ext)s" \
        "$url"
}

download_audio() {
    local url

    read -r -p "TikTok URL: " url
    [[ -z "$url" ]] && return

    mkdir -p "$OUTPUT_DIR"

    yt-dlp \
        --extract-audio \
        --audio-format mp3 \
        --audio-quality 0 \
        --output "$OUTPUT_DIR/%(title).150B.%(ext)s" \
        "$url"
}

change_output_dir() {
    local new_dir

    read -r -p "Output directory [$OUTPUT_DIR]: " new_dir
    if [[ -n "$new_dir" ]]; then
        OUTPUT_DIR="${new_dir/#\~/$HOME}"
        mkdir -p "$OUTPUT_DIR"
        echo "Output directory set to: $OUTPUT_DIR"
    fi
}

pause() {
    echo
    read -r -p "Press Enter to continue..." _
}

main() {
    check_dependencies

    while true; do
        clear
        echo "=============================="
        echo "      TikTok Downloader"
        echo "=============================="
        echo "Output: $OUTPUT_DIR"
        echo
        echo "[1] Download Video (MP4)"
        echo "[2] Download Audio (MP3)"
        echo "[3] Change Output Directory"
        echo "[0] Exit"
        echo

        read -r -p "Choose an option: " choice

        case "$choice" in
            1)
                download_video
                pause
                ;;
            2)
                download_audio
                pause
                ;;
            3)
                change_output_dir
                pause
                ;;
            0)
                echo "Goodbye!"
                exit 0
                ;;
            *)
                echo "Invalid option."
                pause
                ;;
        esac
    done
}

main "$@"
