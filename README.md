# Simple TikTok Downloader

A simple command-line TikTok downloader for Linux using yt-dlp and FFmpeg.

## Dependencies

- yt-dlp
- FFmpeg

## Installation

### Arch Linux

```bash
sudo pacman -S yt-dlp ffmpeg
```

### Debian Based

```bash
sudo apt update
sudo apt install yt-dlp ffmpeg
```

### Fedora Based

```bash
sudo dnf install yt-dlp ffmpeg
```

## Usage

Clone the repository:

```bash
git clone https://github.com/ramdanolii14/simple-tiktok-downloader.git
cd simple-tiktok-downloader
```

Make the script executable:

```bash
chmod +x tt.sh
```

Run the script:

```bash
./tt.sh
```

Follow the menu and paste a TikTok URL.

## Output

Downloaded files are saved to:

```text
~/Videos/TikTok
```

You can change the output directory from the script menu.
