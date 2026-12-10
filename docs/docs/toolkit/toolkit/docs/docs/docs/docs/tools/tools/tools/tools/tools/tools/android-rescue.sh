
#!/usr/bin/env bash

# ANDROID RESCUE DRIVE V4
# MAIN TOOLKIT LAUNCHER
# SAVE THE DATA FIRST

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_menu() {
    clear 2>/dev/null || true

    echo "======================================"
    echo "       ANDROID RESCUE DRIVE V4"
    echo "======================================"
    echo
    echo "       SAVE THE DATA FIRST"
    echo
    echo "1. Device Diagnostics"
    echo "2. Backup Preparation"
    echo "3. Backup Verification"
    echo "4. Recovery Mode Detection"
    echo "5. Guided Recovery"
    echo "6. Safety Controller"
    echo "7. Automatic Backup Copy"
    echo "8. Exit"
    echo
    echo "======================================"
}

run_tool() {
    local TOOL="$1"

    if [ ! -f "$ROOT/tools/$TOOL" ]; then
        echo "ERROR: Tool not found: $TOOL"
        read -r -p "Press Enter to continue..."
        return
    fi

    echo
    echo "Starting $TOOL..."
    echo

    bash "$ROOT/tools/$TOOL"

    echo
    read -r -p "Press Enter to return to menu..."
}

while true; do

    show_menu

    read -r -p "Select an option: " CHOICE

    case "$CHOICE" in
        1) run_tool "android-diagnostics.sh" ;;
        2) run_tool "backup-preflight.sh" ;;
        3) run_tool "verify-backup.sh" ;;
        4) run_tool "detect-recovery-mode.sh" ;;
        5) run_tool "recovery-guide.sh" ;;
        6) run_tool "safety-controller.sh" ;;
        7) run_tool "backup-copy.sh" ;;
        8)
            echo "Thank you for using Android Rescue Drive."
            exit 0
            ;;
        *)
            echo "Invalid selection."
            read -r -p "Press Enter to continue..."
            ;;
    esac

done

