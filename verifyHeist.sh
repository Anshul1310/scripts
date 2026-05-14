#!/bin/bash

# =========================================
# verifyHeist
# Watches Drop_Zone directories
# Detects successful Bashrot heists
# =========================================

SLANG_FILE="/scripts/slang.txt"
LOG_FILE="/var/log/heist.log"

# -----------------------------------------
# Ensure only wardens can access log
# -----------------------------------------

touch "$LOG_FILE"

chown root:wardens "$LOG_FILE"
chmod 640 "$LOG_FILE"

# -----------------------------------------
# Check if inotifywait exists
# -----------------------------------------

if ! command -v inotifywait >/dev/null 2>&1
then
    echo "inotifywait not installed."
    exit 1
fi

# -----------------------------------------
# Monitor all Drop_Zone directories
# -----------------------------------------

inotifywait -m /home/bashers/*/Drop_Zone -e create |
while read path action file
do
    full_path="$path$file"

    # Small delay to ensure file write completed
    sleep 1

    # Skip if not regular file
    if [ ! -f "$full_path" ]
    then
        continue
    fi

    # -------------------------------------
    # Read file content
    # -------------------------------------

    content=$(cat "$full_path" | tr -d '\n')

    # -------------------------------------
    # Validate against slang.txt
    # -------------------------------------

    if grep -qx "$content" "$SLANG_FILE"
    then
        # ---------------------------------
        # Extract basher name
        # ---------------------------------

        basher=$(echo "$path" | cut -d'/' -f4)

        timestamp=$(date "+%Y-%m-%d %H:%M:%S")

        # ---------------------------------
        # Broadcast success
        # ---------------------------------

        wall "🔥 HEIST SUCCESS 🔥
Basher '$basher' successfully stole the Bashrot using word: '$content'"

        # ---------------------------------
        # Log event
        # ---------------------------------

        echo "[$timestamp] | $basher | $file | $content" >> "$LOG_FILE"
    fi
done