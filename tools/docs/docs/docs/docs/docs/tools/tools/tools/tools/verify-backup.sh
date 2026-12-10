

#!/usr/bin/env bash
set -uo pipefail

echo "======================================"
echo "       ANDROID RESCUE DRIVE"
echo "       BACKUP VERIFICATION"
echo "======================================"
echo

read -r -p "Original source folder: " SOURCE
read -r -p "Backup destination folder: " DESTINATION

if [[ ! -d "$SOURCE" || ! -d "$DESTINATION" ]]; then
    echo "ERROR: Source or destination missing."
    exit 1
fi

SOURCE=$(cd "$SOURCE" && pwd -P)
DESTINATION=$(cd "$DESTINATION" && pwd -P)

if [[ "$SOURCE" == "$DESTINATION" ]]; then
    echo "ERROR: Source and destination are identical."
    exit 1
fi

case "$DESTINATION/" in
    "$SOURCE/"*)
        echo "ERROR: Destination is inside source."
        exit 1
        ;;
esac

case "$SOURCE/" in
    "$DESTINATION/"*)
        echo "ERROR: Source is inside destination."
        exit 1
        ;;
esac

CHECKED=0
MISSING=0
MISMATCH=0
EXTRA=0
ERRORS=0

echo
echo "Checking original files..."
echo

while IFS= read -r -d '' FILE; do
    RELATIVE="${FILE#"$SOURCE"/}"
    BACKUP="$DESTINATION/$RELATIVE"

    if [[ ! -f "$BACKUP" ]]; then
        echo "MISSING: $RELATIVE"
        MISSING=$((MISSING + 1))
        continue
    fi

    ORIGINAL_HASH=$(sha256sum -- "$FILE" 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        echo "READ ERROR: $RELATIVE"
        ERRORS=$((ERRORS + 1))
        continue
    fi

    BACKUP_HASH=$(sha256sum -- "$BACKUP" 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        echo "BACKUP READ ERROR: $RELATIVE"
        ERRORS=$((ERRORS + 1))
        continue
    fi

    ORIGINAL_HASH="${ORIGINAL_HASH%% *}"
    BACKUP_HASH="${BACKUP_HASH%% *}"

    CHECKED=$((CHECKED + 1))

    if [[ "$ORIGINAL_HASH" == "$BACKUP_HASH" ]]; then
        echo "MATCH: $RELATIVE"
    else
        echo "MISMATCH: $RELATIVE"
        MISMATCH=$((MISMATCH + 1))
    fi

done < <(find "$SOURCE" -type f -print0)

echo
echo "Checking for extra destination files..."

while IFS= read -r -d '' FILE; do
    RELATIVE="${FILE#"$DESTINATION"/}"

    if [[ ! -f "$SOURCE/$RELATIVE" ]]; then
        echo "EXTRA: $RELATIVE"
        EXTRA=$((EXTRA + 1))
    fi
done < <(find "$DESTINATION" -type f -print0)

echo
echo "======================================"
echo "       VERIFICATION RESULTS"
echo "======================================"
echo "Files checked: $CHECKED"
echo "Missing: $MISSING"
echo "Mismatched: $MISMATCH"
echo "Extra destination files: $EXTRA"
echo "Read errors: $ERRORS"
echo

if (( CHECKED > 0 && MISSING == 0 && MISMATCH == 0 && EXTRA == 0 && ERRORS == 0 )); then
    echo "RESULT: VERIFICATION PASSED."
    exit 0
else
    echo "RESULT: VERIFICATION FAILED."
    echo "Keep original files untouched."
    exit 1
fi
