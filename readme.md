# Bash Pomodoro Timer

A beautiful, feature-rich Pomodoro timer for your terminal with a colorful progress bar, pause/resume functionality, and Pomodoro technique presets.

![Terminal Timer](https://img.shields.io/badge/terminal-timer-brightgreen)
![Bash](https://img.shields.io/badge/bash-4.0%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

### Visual Design
- **Centered display** - Automatically centered in your terminal window
- **Colorful gradient progress bar** - Purple-to-teal gradient with smooth animation
- **Real-time updates** - Live progress percentage and remaining time
- **Dynamic terminal resize** - Automatically adjusts when you resize your terminal

### Functionality
- **Pause/Resume** - Press SPACE to pause and resume your timer
- **Pomodoro presets** - Built-in work session (25min), short break (5min), and long break (15min)
- **Custom durations** - Set any duration from 1-999 minutes
- **Input validation** - Robust error handling for invalid inputs
- **Clean exit** - Graceful shutdown with Ctrl+C
- **Completion alerts** - Visual and audio notifications when timer completes
- **Configuration file** - Customize defaults via `~/.pomodoro.conf`

## Requirements

- Bash shell (version 4.0 or later)
- A terminal that supports:
  - ANSI escape sequences
  - Unicode characters (for progress bar blocks)
  - 256-color mode (for gradients)

Tested on: Linux, macOS, WSL

## Installation

1. Clone the repository:
   ```bash
   git clone git@github.com:seanzamora/bash-pomodoro.git
   cd bash-pomodoro
   ```

2. Make the script executable:
   ```bash
   chmod +x pomodoro.sh
   ```

3. (Optional) Create a symlink for easy access:
   ```bash
   sudo ln -s "$(pwd)/pomodoro.sh" /usr/local/bin/pomodoro
   ```

## Usage

### Basic Usage

```bash
# Custom duration (in minutes)
./pomodoro.sh 25

# Or if you created a symlink
pomodoro 25
```

### Pomodoro Presets

```bash
# Work session (25 minutes)
./pomodoro.sh --work
./pomodoro.sh -w

# Short break (5 minutes)
./pomodoro.sh --short-break
./pomodoro.sh -s

# Long break (15 minutes)
./pomodoro.sh --long-break
./pomodoro.sh -l
```

### Interactive Controls

While the timer is running:
- **SPACE** - Pause/Resume the timer
- **Q** - Quit the timer

### Help

```bash
./pomodoro.sh --help
```

## Configuration

Create a configuration file at `~/.pomodoro.conf` to customize default values:

```bash
# Copy the example configuration
cp .pomodoro.conf.example ~/.pomodoro.conf

# Edit with your preferred editor
nano ~/.pomodoro.conf
```

Configuration options:
```bash
# Timer durations (in minutes)
WORK_MINUTES=25
SHORT_BREAK_MINUTES=5
LONG_BREAK_MINUTES=15

# Color customization (ANSI codes)
YELLOW='\033[1;33m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
BG_GRAY='\033[48;5;236m'
```

## The Pomodoro Technique

The Pomodoro Technique is a time management method that uses a timer to break work into intervals:

1. **Work** for 25 minutes (`pomodoro --work`)
2. Take a **short break** for 5 minutes (`pomodoro --short-break`)
3. After 4 work sessions, take a **long break** for 15-30 minutes (`pomodoro --long-break`)

This script makes it easy to follow this technique right from your terminal!

## Examples

```bash
# Standard Pomodoro work session
./pomodoro.sh -w

# Quick 10-minute focused work
./pomodoro.sh 10

# Long deep work session
./pomodoro.sh 90

# Short break after a session
./pomodoro.sh -s
```

## Troubleshooting

### Timer not centered correctly
- Ensure your terminal window is large enough (minimum 60 columns recommended)
- Try resizing your terminal window before running the script
- Check if your terminal fully supports ANSI escape sequences

### Colors not displaying
- Verify your terminal supports 256-color mode
- Try a different terminal emulator (e.g., iTerm2, GNOME Terminal, Windows Terminal)

### Audio alert not working
- Check your system volume
- Ensure terminal bell is enabled in your terminal preferences

### Pause/Resume not responding
- Make sure your terminal is focused
- Some terminal emulators may intercept the SPACE key

## Contributing

Contributions are welcome! Here's how you can help:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Ideas for Contributions
- Session history tracking
- Export completed sessions to CSV
- Sound customization
- Theme support
- Multiple timer profiles

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Inspired by the Pomodoro Technique® by Francesco Cirillo
- Thanks to the Bash community for terminal manipulation resources
- Contributors who have helped improve this project

## Changelog

### Version 2.0 (Enhanced)
- Added pause/resume functionality (SPACE key)
- Added Pomodoro technique presets (--work, --short-break, --long-break)
- Added input validation and error handling
- Added signal handling for clean exit (Ctrl+C)
- Added terminal resize support
- Added configuration file support (~/.pomodoro.conf)
- Added completion message with visual indicator
- Improved audio alerts (3 beeps)
- Removed commented code
- Added help command (--help)
- Enhanced documentation

### Version 1.0 (Original)
- Basic countdown timer
- Centered visual display
- Gradient progress bar
- Customizable duration
