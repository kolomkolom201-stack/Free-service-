#!/system/bin/sh

# ───────── Color Definitions ─────────
GREEN='\033[1;32m'
RED='\033[1;31m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
PURPLE='\033[1;35m'
YELLOW='\033[1;33m'
WHITE='\033[1;37m'
NC='\033[0m'

# ───────── Root Check ─────────
if [ "$(id -u)" -ne 0 ]; then
    clear
    echo "${RED}╔══════════════════════════════════════════════════════╗${NC}"
    echo "${RED}║  [✗] ROOT PERMISSION REQUIRED                        ║${NC}"
    echo "${RED}║  Run this script with ROOT in MT Manager.            ║${NC}"
    echo "${RED}╚══════════════════════════════════════════════════════╝${NC}"
    exit 1
fi

# ───────── Self-identity resolve (auto-delete এর জন্য) ─────────
SCRIPT_NAME=$(basename "$0")

# ───────── Base64 Decoded Values ─────────
BACKUP_DIR="/data/local/tmp/.akatsuki_core"

OLD_STR_1=$(echo "ZjAwY2VmMGYwYjFiYTI2NDdiZTZmMmU1MjE3NjhhNzI=" | base64 -d)
NEW_STR_1=$(echo "MjE2YTcxMTNiN2YxYmM3NGViMjI4OWQ0N2YyYTQwNmQ=" | base64 -d)

PATH_MAX=$(echo "L2RhdGEvdXNlci8wL2NvbS5kdHMuZnJlZWZpcmVtYXgvZmlsZXMvc3BsaXRfYXNzZXRfcGFja19pbnN0YWxsX3RpbWUuYXBrLnBkY2FjaGU=" | base64 -d)

# ───────── Epic Loader ─────────
epic_load() {
    echo ""
    echo "${CYAN}[◈] INITIALIZING AKATSUKI TEAM MODULE...${NC}"
    sleep 0.4
    echo "${PURPLE}[◈] Synchronizing pointers and modifying blocks...${NC}"
    sleep 0.6
    echo "${PURPLE}[◈] Reorganizing cache structures...${NC}"
    sleep 0.6
    echo -n "${GREEN}[APPLYING] ───["
    i=0
    while [ $i -lt 20 ]; do
        echo -n "█"
        sleep 0.10
        i=$((i+1))
    done
    echo "] 100%${NC}"
    echo ""
}

# ───────── Patch Function ─────────
patch_hologram() {
    TARGET_PATH=$1
    FILE_NAME=$(basename "$TARGET_PATH")
    BACKUP_FILE="${BACKUP_DIR}/${FILE_NAME}_max.bak"

    if [ -f "$TARGET_PATH" ]; then
        echo ""
        echo "${GREEN}[✓] TARGET DETECTED: FREE FIRE MAX${NC}"

        if [ ! -d "$BACKUP_DIR" ]; then
            mkdir -p "$BACKUP_DIR"
            chmod 700 "$BACKUP_DIR"
        fi

        if [ ! -f "$BACKUP_FILE" ]; then
            cp "$TARGET_PATH" "$BACKUP_FILE"
            echo "${CYAN}[ℹ] Security backup created successfully.${NC}"
        fi

        if sed -i "s/$OLD_STR_1/$NEW_STR_1/g" "$TARGET_PATH"; then
            epic_load
            echo "${GREEN}[★][SUCCESS] HOLOGRAM ACTIVATED!${NC}"
        else
            echo "${RED}[✗][ERROR] Failed to modify the target file.${NC}"
        fi

        chmod 660 "$TARGET_PATH"
        chown vold:everybody "$TARGET_PATH" 2>/dev/null || chmod 777 "$TARGET_PATH"
        return 0
    else
        echo ""
        echo "${RED}[✗][CRITICAL ERROR] Target file not found.${NC}"
        return 1
    fi
}

# ───────── Self-Destruct: /data/local/tmp/ থেকে নিজেকে মুছে ফেলা ─────────
self_destruct() {
    echo ""
    echo "${CYAN}[◈] Locating script inside /data/local/tmp/...${NC}"
    sleep 0.5

    # Background এ ডিলিট — parent exit হওয়ার পর ফাইল লক ছেড়ে দিলে rm কাজ করবে
    (
        sleep 1.5
        find /data/local/tmp -type f -name "$SCRIPT_NAME" 2>/dev/null | while read -r f; do
            rm -f -- "$f" 2>/dev/null
        done
    ) >/dev/null 2>&1 &

    echo "${YELLOW}[✓] Cleanup scheduled. Script will disappear from /data/local/tmp/${NC}"
    sleep 1
    exit 0
}

# ═══════════════════════════════════════════
#               AUTO EXECUTION
# ═══════════════════════════════════════════

clear
echo "${PURPLE}╔══════════════════════════════════════════════════════╗${NC}"
echo "${PURPLE}║           AKATSUKI TEAM  —  HOLOGRAM PANEL          ║${NC}"
echo "${PURPLE}║                    AUTO MODE                        ║${NC}"
echo "${PURPLE}╚══════════════════════════════════════════════════════╝${NC}"
echo "${CYAN} ════════════════════════════════════════════════════ ${NC}"
echo "  ${CYAN}◈ [ FREE FIRE MAX ] ◈${NC}"
echo "${CYAN} ════════════════════════════════════════════════════ ${NC}"

# Step 1: Auto patch
patch_hologram "$PATH_MAX"
RESULT=$?

echo ""
echo "${GREEN} ════════════════════════════════════════════════════ ${NC}"
if [ $RESULT -eq 0 ]; then
    echo "${GREEN}        PROCESS COMPLETED SUCCESSFULLY               ${NC}"
else
    echo "${RED}        PROCESS FINISHED WITH ERRORS                  ${NC}"
fi
echo "${GREEN} ════════════════════════════════════════════════════ ${NC}"
echo ""

# Step 2: Auto delete this .sh from /data/local/tmp/
self_destruct