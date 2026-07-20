# MKV Swap Audio / Subtitle

Reorders audio or subtitle tracks in MKV files. Works on all `.mkv` files in the current directory.

- **swap_audio.sh** — reverses audio track order (last audio becomes first)
- **swap_subtitle.sh** — reverses subtitle track order
- **swap_audio.bat** / **swap_subtitle.bat** — Windows equivalents

## Requirements

- **mkvmerge** (from [MKVToolNix](https://mkvtoolnix.download/))

## Installation

### Linux

```bash
# Debian / Ubuntu / Mint
sudo apt install mkvtoolnix

# Fedora
sudo dnf install mkvtoolnix

# Arch Linux
sudo pacman -S mkvtoolnix-cli

# openSUSE
sudo zypper install mkvtoolnix
```

### Windows

Download and install [MKVToolNix](https://mkvtoolnix.download/) (ensure "Add to PATH" is checked).

## Usage

Place the scripts in the same directory as your `.mkv` files and run:

```bash
# Reverse audio track order
./swap_audio.sh

# Reverse subtitle track order
./swap_subtitle.sh
```

Or place them anywhere in your `PATH` and run from any directory with MKV files.

## How it works

1. Scans all `.mkv` files in the current directory
2. Parses track IDs (video, audio, subtitle) using `mkvmerge -i`
3. Reorders tracks with `mkvmerge --track-order`:
   - **swap_audio**: video → reversed audio → subtitle
   - **swap_subtitle**: video → audio → reversed subtitle
4. Replaces the original file with the remuxed version

## License

MIT
