#!/bin/bash

# Bash Pomodoro Timer - Enhanced Version
# Features: Input validation, pause/resume, presets, signal handling, terminal resize support

# Configuration (can be overridden by ~/.pomodoro.conf)
WORK_MINUTES=25
SHORT_BREAK_MINUTES=5
LONG_BREAK_MINUTES=15

# Load user configuration if exists
CONFIG_FILE="${HOME}/.pomodoro.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# State variables
paused=false
pause_time=0
total_pause_duration=0

# Cleanup function
cleanup() {
    printf "\033[?25h"  # Show cursor
    tput cnorm 2>/dev/null  # Ensure cursor is visible
    printf "\033[${TERM_LINES};0H\n"  # Move to bottom
    exit 0
}

# Signal handlers
trap cleanup SIGINT SIGTERM EXIT

# Function to show usage
show_usage() {
    echo "Bash Pomodoro Timer - Visual countdown timer"
    echo ""
    echo "Usage: $0 [OPTIONS] [minutes]"
    echo ""
    echo "Arguments:"
    echo "  minutes              Duration in minutes (1-999)"
    echo ""
    echo "Options:"
    echo "  -w, --work          Start a work session (${WORK_MINUTES} min)"
    echo "  -s, --short-break   Start a short break (${SHORT_BREAK_MINUTES} min)"
    echo "  -l, --long-break    Start a long break (${LONG_BREAK_MINUTES} min)"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Controls:"
    echo "  SPACE               Pause/Resume timer"
    echo "  q                   Quit timer"
    echo ""
    echo "Examples:"
    echo "  $0 25              # 25 minute timer"
    echo "  $0 --work          # Standard work session"
    echo "  $0 -s              # Short break"
    echo ""
}

# Function to validate numeric input
validate_minutes() {
    local input=$1
    if ! [[ "$input" =~ ^[0-9]+$ ]]; then
        echo "Error: Minutes must be a positive integer" >&2
        return 1
    fi
    if [ "$input" -lt 1 ] || [ "$input" -gt 999 ]; then
        echo "Error: Minutes must be between 1 and 999" >&2
        return 1
    fi
    return 0
}

# Parse command line arguments
minutes=""
case "${1:-}" in
    -h|--help)
        show_usage
        exit 0
        ;;
    -w|--work)
        minutes=$WORK_MINUTES
        timer_type="Work Session"
        ;;
    -s|--short-break)
        minutes=$SHORT_BREAK_MINUTES
        timer_type="Short Break"
        ;;
    -l|--long-break)
        minutes=$LONG_BREAK_MINUTES
        timer_type="Long Break"
        ;;
    "")
        show_usage
        exit 1
        ;;
    *)
        minutes=$1
        timer_type="Custom Timer"
        ;;
esac

# Validate input
if ! validate_minutes "$minutes"; then
    exit 1
fi

# Get terminal size (will be updated on resize)
update_terminal_size() {
    TERM_LINES=$(tput lines)
    TERM_COLS=$(tput cols)
}
update_terminal_size

# Handle terminal resize
trap update_terminal_size SIGWINCH

# Convert minutes to seconds
total_seconds=$((60 * minutes))
start_time=$(date +%s)
start_time_formatted=$(date '+%I:%M:%S %p')

# ANSI color codes
YELLOW='\033[1;33m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
NC='\033[0m' # No Color
BG_GRAY='\033[48;5;236m' # Dark gray background

# Unicode block characters for gradient
blocks=(' ' '▏' '▎' '▍' '▌' '▋' '▊' '▉' '█')

# Function to interpolate colors
interpolate_color() {
    local percentage=$1
    local r1=85  # Purple RGB
    local g1=26
    local b1=139
    local r2=0   # Teal RGB
    local g2=128
    local b2=128

    local r=$(( (r2 - r1) * percentage / 100 + r1 ))
    local g=$(( (g2 - g1) * percentage / 100 + g1 ))
    local b=$(( (b2 - b1) * percentage / 100 + b1 ))

    printf "\033[38;2;%d;%d;%dm" $r $g $b
}

# Function to draw the progress bar
draw_progress_bar() {
    local width=50
    local percentage=$1
    local filled_width=$((width * percentage / 100))
    local partial_block=$(( (percentage * width * 8 / 100) % 8 ))

    # Clear the screen
    clear

    # Calculate vertical position (centered)
    local v_center=$((TERM_LINES / 2))
    local v_start=$((v_center - 2))
    local v_info=$((v_center - 1))
    local v_controls=$((v_center + 2))

    # Print timer type (centered)
    local type_length=${#timer_type}
    local type_start=$(( (TERM_COLS - type_length) / 2 ))
    printf "\033[${v_start};${type_start}H${CYAN}${timer_type}${NC}"

    # Print percentage and timer (centered)
    local status_indicator=""
    if [ "$paused" = true ]; then
        status_indicator="${YELLOW}[PAUSED]${NC} "
    fi
    local info_text="  Started: ${start_time_formatted}  Progress: ${percentage}%%  Remaining: $(printf "%02d:%02d" $((remaining / 60)) $((remaining % 60)))  "
    local info_text_raw="  Started: ${start_time_formatted}  Progress: ${percentage}%  Remaining: $(printf "%02d:%02d" $((remaining / 60)) $((remaining % 60)))  "
    local info_text_length=${#info_text_raw}
    local info_text_start=$(( (TERM_COLS - info_text_length) / 2 ))
    printf "\033[${v_info};${info_text_start}H${status_indicator}${YELLOW}${info_text}${NC}"

    # Print background and progress bar (centered)
    local bar_start=$(( (TERM_COLS - width) / 2 ))
    printf "\033[${v_center};${bar_start}H${BG_GRAY}"
    for ((i = 0; i < width; i++)); do
        if [ $i -lt $filled_width ]; then
            local color=$(interpolate_color $((i * 100 / width)))
            printf "${color}█${NC}${BG_GRAY}"
        elif [ $i -eq $filled_width ] && [ $partial_block -gt 0 ]; then
            local color=$(interpolate_color $percentage)
            printf "${color}${blocks[$partial_block]}${NC}${BG_GRAY}"
        else
            printf " "
        fi
    done
    printf "${NC}"

    # Print controls (centered)
    local controls_text="[SPACE] Pause/Resume  [Q] Quit"
    local controls_length=${#controls_text}
    local controls_start=$(( (TERM_COLS - controls_length) / 2 ))
    printf "\033[${v_controls};${controls_start}H${controls_text}"
}

# Function to read single keypress without blocking
read_key() {
    local key=""
    IFS= read -t 0.1 -n 1 -s key 2>/dev/null
    echo "$key"
}

# Hide cursor
printf "\033[?25l"
tput civis 2>/dev/null

# Set terminal to raw mode for key detection
stty -echo -icanon time 0 min 0 2>/dev/null

# Main loop
while true; do
    # Check for keypresses
    key=$(read_key)
    if [ "$key" = " " ]; then
        if [ "$paused" = true ]; then
            # Resume
            paused=false
            pause_duration=$(($(date +%s) - pause_time))
            total_pause_duration=$((total_pause_duration + pause_duration))
        else
            # Pause
            paused=true
            pause_time=$(date +%s)
        fi
    elif [ "$key" = "q" ] || [ "$key" = "Q" ]; then
        break
    fi

    if [ "$paused" = false ]; then
        current_time=$(date +%s)
        elapsed=$((current_time - start_time - total_pause_duration))
        remaining=$((total_seconds - elapsed))

        if [ $remaining -le 0 ]; then
            percentage=100
            remaining=0
            draw_progress_bar $percentage

            # Completion message
            local v_complete=$((TERM_LINES / 2 + 3))
            local complete_text="${GREEN}✓ Timer completed!${NC}"
            local complete_text_raw="✓ Timer completed!"
            local complete_length=${#complete_text_raw}
            local complete_start=$(( (TERM_COLS - complete_length) / 2 ))
            printf "\033[${v_complete};${complete_start}H${complete_text}"

            # Sound alert (multiple beeps)
            for i in {1..3}; do
                echo -e "\a"
                sleep 0.2
            done

            sleep 2
            break
        fi

        percentage=$((100 * elapsed / total_seconds))
    fi

    # Draw the progress bar
    draw_progress_bar $percentage

    sleep 0.1
done

# Restore terminal settings
stty sane 2>/dev/null

# Show cursor and move it to the bottom of the screen
printf "\033[?25h"
tput cnorm 2>/dev/null
printf "\033[${TERM_LINES};0H\n"
