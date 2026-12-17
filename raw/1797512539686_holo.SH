#!/system/bin/sh
# ─────────────────────────────────────────────
#  AKATSUKI  ·  lib replacer
# ─────────────────────────────────────────────

APP="com.dts.freefiremax"
TARGET_LIB="libcrashlytics-common.so"
BACKUP="/data/local/tmp/vex.env"
PAYLOAD_TMP="/data/local/tmp/payload.so"
LIBPATH_TMP="/data/local/tmp/.vex_lp"

URL1="https://cdn.jsdelivr.net/gh/zxidesert/Lib-Replacer@main/lib.so"
URL2="https://raw.githubusercontent.com/zxidesert/Lib-Replacer/main/lib.so"
URL3="https://github.com/zxidesert/Lib-Replacer/raw/refs/heads/main/lib.so"

R='\033[1;31m'; W='\033[1;37m'; G='\033[1;32m'; D='\033[0;90m'; N='\033[0m'

S0="⠋"; S1="⠙"; S2="⠹"; S3="⠸"; S4="⠼"
S5="⠴"; S6="⠦"; S7="⠧"; S8="⠇"; S9="⠏"

spin_char() {
  case $(( $1 % 10 )) in
    0) printf "%s" "$S0";;  1) printf "%s" "$S1";;
    2) printf "%s" "$S2";;  3) printf "%s" "$S3";;
    4) printf "%s" "$S4";;  5) printf "%s" "$S5";;
    6) printf "%s" "$S6";;  7) printf "%s" "$S7";;
    8) printf "%s" "$S8";;  9) printf "%s" "$S9";;
  esac
}

banner() {
  printf "\033[2J\033[H"
  printf "${R}"
  cat <<'EOF'
                 .-""""""-.
              .-'          '-.
            .'                '.
           /      AKATSUKI      \
          |                     |
           \                   /
            '.               .'
              '-._________.-'
EOF
  printf "${N}\n"
  printf "        ${D}━━━━━━━━━━━━━━━━━━━━━━━━━${N}\n"
  printf "        ${R}${W}A K A T S U K I${N} ${D}· lib replacer${N}\n"
  printf "        ${D}━━━━━━━━━━━━━━━━━━━━━━━━━${N}\n\n"
  sleep 0.6
}

do_step() {
  msg="$1"; shift
  "$@" >/dev/null 2>&1 &
  pid=$!
  i=0; MIN=5
  while :; do
    if ! kill -0 $pid 2>/dev/null && [ $i -ge $MIN ]; then break; fi
    sc=$(spin_char $i)
    printf "\r  ${R}${sc}${N}  ${W}${msg}${N}   "
    i=$((i+1)); sleep 0.09
  done
  wait $pid; rc=$?
  printf "\r\033[K"
  return $rc
}

do_step_download() {
  rm -f "$PAYLOAD_TMP"
  download >/dev/null 2>&1 &
  pid=$!
  i=0; MIN=5
  while :; do
    if ! kill -0 $pid 2>/dev/null && [ $i -ge $MIN ]; then break; fi
    sz=0
    [ -f "$PAYLOAD_TMP" ] && sz=$(wc -c < "$PAYLOAD_TMP" | tr -d ' ')
    sc=$(spin_char $i)
    printf "\r  ${R}${sc}${N}  ${W}loading module${N}  ${D}(%s B)${N}   " "$sz"
    i=$((i+1)); sleep 0.12
  done
  wait $pid; rc=$?
  printf "\r\033[K"
  return $rc
}

find_lib() {
  find /data/app -type f -name "$TARGET_LIB" 2>/dev/null \
    | grep "$APP" | head -n 1 > "$LIBPATH_TMP"
}

backup_lib() {
  if [ ! -f "$BACKUP" ] || [ ! -s "$BACKUP" ]; then
    cp "$LIB_PATH" "$BACKUP" && chmod 644 "$BACKUP"
  fi
}

download() {
  if command -v curl >/dev/null 2>&1; then
    for url in "$URL1" "$URL2" "$URL3"; do
      curl -fsSL --connect-timeout 8 --max-time 40 \
        -o "$PAYLOAD_TMP" "$url" 2>/dev/null \
        && [ -s "$PAYLOAD_TMP" ] && return 0
    done
    return 1
  elif command -v wget >/dev/null 2>&1; then
    for url in "$URL1" "$URL2" "$URL3"; do
      wget -q --timeout=15 -O "$PAYLOAD_TMP" "$url" 2>/dev/null \
        && [ -s "$PAYLOAD_TMP" ] && return 0
    done
    return 1
  fi
  return 1
}

patch_lib() {
  am force-stop "$APP" 2>/dev/null
  sleep 0.5
  cp "$PAYLOAD_TMP" "$LIB_PATH"
  chmod 755 "$LIB_PATH"
  chown root:root "$LIB_PATH" 2>/dev/null
}

restore_lib() {
  cp "$BACKUP" "$LIB_PATH"
  chmod 755 "$LIB_PATH"
  chown root:root "$LIB_PATH" 2>/dev/null
}

# ═════════════════════════════════════════════
#  MAIN
# ═════════════════════════════════════════════

if [ "$(id -u)" != "0" ]; then
  printf "  ${R}✗${N}  ${W}root required${N}\n"; exit 1
fi

banner

rm -f "$LIBPATH_TMP"
do_step "scanning environment" find_lib
LIB_PATH=$(cat "$LIBPATH_TMP" 2>/dev/null)
rm -f "$LIBPATH_TMP"
if [ -z "$LIB_PATH" ]; then
  printf "  ${R}✗${N}  ${W}component not found${N}\n"; exit 1
fi
printf "  ${G}✓${N}  ${W}component ready${N}\n\n"

if [ ! -f "$BACKUP" ] || [ ! -s "$BACKUP" ]; then
  do_step "preparing safepoint" backup_lib
  printf "  ${G}✓${N}  ${W}safepoint created${N}\n\n"
else
  printf "  ${G}✓${N}  ${W}safepoint ready${N}\n\n"
fi

do_step_download
if [ ! -s "$PAYLOAD_TMP" ]; then
  printf "  ${R}✗${N}  ${W}module load failed${N}\n"
  printf "     ${D}network unreachable — try again${N}\n"
  exit 1
fi
SIZE=$(wc -c < "$PAYLOAD_TMP" | tr -d ' ')
printf "  ${G}✓${N}  ${W}module loaded${N} ${D}(${SIZE} bytes)${N}\n\n"

do_step "applying patch" patch_lib
printf "  ${G}✓${N}  ${W}patch applied${N}\n\n"

cleanup() {
  printf "\r\033[K"
  printf "  ${R}${S0}${N}  ${W}reverting changes...${N}\n"
  restore_lib
  am force-stop "$APP" 2>/dev/null
  rm -f "$PAYLOAD_TMP"
  printf "  ${G}✓${N}  ${W}system restored${N}\n"
  exit 0
}
trap cleanup INT TERM

printf "  ${R}${S0}${N}  ${W}starting session...${N}\n"
monkey -p "$APP" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1

PID=""; i=0
while [ $i -lt 30 ]; do
  PID=$(pidof "$APP" 2>/dev/null | awk '{print $1}')
  [ -n "$PID" ] && break
  i=$((i+1)); sleep 1
done
if [ -z "$PID" ]; then
  printf "\r\033[K  ${R}✗${N}  ${W}start failed${N}\n"
  restore_lib; exit 1
fi
printf "\r\033[K  ${G}✓${N}  ${W}session live${N}\n\n"
sleep 3

MISS=0; i=0
while true; do
  if ! kill -0 "$PID" 2>/dev/null; then
    printf "\r\033[K  ${R}●${N}  ${W}session ended${N}\n"; break
  fi

  STATE="active"
  FG_RAW=$(dumpsys activity activities 2>/dev/null)
  if [ -n "$FG_RAW" ]; then
    FG=$(echo "$FG_RAW" | grep "ResumedActivity" | grep "$APP" | head -n 1)
    if [ -z "$FG" ]; then
      MISS=$((MISS+1)); STATE="idle"
      if [ $MISS -ge 3 ]; then
        printf "\r\033[K  ${R}●${N}  ${W}session idle${N}\n"; break
      fi
    else
      MISS=0
    fi
  fi

  sc=$(spin_char $i)
  printf "\r  ${R}${sc}${N}  ${W}shield running${N}  ${D}·  %s${N}   " "$STATE"
  i=$((i+1)); sleep 1
done

printf "  ${R}${S0}${N}  ${W}reverting changes...${N}\n"
restore_lib
am force-stop "$APP" 2>/dev/null
rm -f "$PAYLOAD_TMP"
printf "  ${G}✓${N}  ${W}system restored${N}\n"
printf "\n  ${R}${W}AKATSUKI${N} ${D}· session complete${N}\n\n"