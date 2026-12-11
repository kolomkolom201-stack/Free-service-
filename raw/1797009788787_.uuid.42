#!/system/bin/sh

GREEN='\033[1;32m'        
RED='\033[1;31m'          
BLUE='\033[1;34m'         
CYAN='\033[1;36m'         
PURPLE='\033[1;35m'       
YELLOW='\033[1;33m'       
WHITE='\033[1;37m'       
NC='\033[0m'              

if [ "$(id -u)" -ne 0 ]; then
    clear
    echo "${RED}╔══════════════════════════════════════════════════════╗${NC}"
    echo "${RED}║  [✗] ACCESO ROOT DENEGADO                            ║${NC}"
    echo "${RED}║  Ejecuta este script como ROOT dentro de MT Manager. ║${NC}"
    echo "${RED}╚══════════════════════════════════════════════════════╝${NC}"
    exit 1
fi

clear
echo "${CYAN}[⚡] CONECTANDO AL SERVIDOR NGNOD...${NC}"

EXPIRE_TS=1796061600

CURRENT_TS=$(date +%s 2>/dev/null)

if [ -z "$CURRENT_TS" ] || [ "$CURRENT_TS" -lt 1700000000 ]; then
    echo ""
    echo "${RED}╔══════════════════════════════════════════════════════╗${NC}"
    echo "${RED}║  [✗] ERROR DE CONEXIÓN                               ║${NC}"
    echo "${RED}║  Se requiere conexión a internet activa.             ║${NC}"
    echo "${RED}╚══════════════════════════════════════════════════════╝${NC}"
    exit 1
fi

if [ "$CURRENT_TS" -gt "$EXPIRE_TS" ]; then
    echo ""
    echo "${RED}╔══════════════════════════════════════════════════════╗${NC}"
    echo "${RED}║  [✗] LICENCIA EXPIRADA                               ║${NC}"
    echo "${RED}║  Esta versión del software ya no está activa.        ║${NC}"
    echo "${RED}╚══════════════════════════════════════════════════════╝${NC}"
    exit 1
fi

BACKUP_DIR="/data/local/tmp/.ngmod_core"

OLD_STR_1=$(echo "ZjAwY2VmMGYwYjFiYTI2NDdiZTZmMmU1MjE3NjhhNzI=" | base64 -d)
NEW_STR_1=$(echo "MjE2YTcxMTNiN2YxYmM3NGViMjI4OWQ0N2YyYTQwNmQ=" | base64 -d)

OLD_STR_GLOO=$(echo "ZmIxNDlkMGRiODYzMDU2NDZiMTg3ZGJlNDI5ZDhjMjM=" | base64 -d)
NEW_STR_GLOO=$(echo "ODNkY2JlYWM2MmM3Y2U1NDM4MTFiOTQ3ZjZmYzEyZTU=" | base64 -d)

PATH_MAX=$(echo "L2RhdGEvdXNlci8wL2NvbS5kdHMuZnJlZWZpcmVtYXgvZmlsZXMvc3BsaXRfYXNzZXRfcGFja19pbnN0YWxsX3RpbWUuYXBrLnBkY2FjaGU=" | base64 -d)
PATH_REG=$(echo "L2RhdGEvdXNlci8wL2NvbS5kdHMuZnJlZWZpcmV0aC9maWxlcy9zcGxpdF9hc3NldF9wYWNrX2luc3RhbGxfdGltZS5hcGsucGRjYWNoZQ==" | base64 -d)

epic_load() {
    echo ""
    echo "${CYAN}[⚡] INICIALIZANDO NÚCLEO DEL SISTEMA NG MOD...${NC}"
    sleep 0.5
    echo "${BLUE}[⚡] Re-enrutando assets e inyectando segmentos de memoria...${NC}"
    sleep 0.8
    echo "${BLUE}[⚡] Re-indexando estructuras de datos objetivo...${NC}"
    sleep 0.8

    echo -n "${PURPLE}[DEPLOYING] ───["
    for i in {1..20}; do
        echo -n "█"
        sleep 0.15
    done
    echo "] 100%${NC}"
    echo ""
}

patch_file() {
    TARGET_PATH=$1
    GAME_NAME=$2
    MODE=$3

    FILE_NAME=$(basename "$TARGET_PATH")
    if [ "$GAME_NAME" = "FREE FIRE MAX" ]; then
        BACKUP_FILE="${BACKUP_DIR}/${FILE_NAME}_max.bak"
    else
        BACKUP_FILE="${BACKUP_DIR}/${FILE_NAME}_reg.bak"
    fi

    if [ -f "$TARGET_PATH" ]; then
        echo ""
        echo "${GREEN}[✓] OBJETIVO LOCALIZADO: $GAME_NAME${NC}"

        if [ ! -d "$BACKUP_DIR" ]; then
            mkdir -p "$BACKUP_DIR"
            chmod 700 "$BACKUP_DIR"
        fi

        if [ ! -f "$BACKUP_FILE" ]; then
            cp "$TARGET_PATH" "$BACKUP_FILE"
            echo "${BLUE}[ℹ] Datos originales respaldados en núcleo root.${NC}"
        fi

        if [ "$MODE" -eq 1 ]; then
            if sed -i "s/$OLD_STR_1/$NEW_STR_1/g" "$TARGET_PATH"; then
                epic_load
                echo "${GREEN}[⚡][ÉXITO] HOLOGRAMA INYECTADO!${NC}"
            else
                echo "${RED}[✗][ERROR] Falló el parcheo de memoria central.${NC}"
            fi
        elif [ "$MODE" -eq 2 ]; then
            if sed -i "s/$OLD_STR_GLOO/$NEW_STR_GLOO/g" "$TARGET_PATH"; then
                epic_load
                echo "${GREEN}[⚡][ÉXITO] GLOO INVISIBLE INYECTADO!${NC}"
            else
                echo "${RED}[✗][ERROR] Falló el parcheo de memoria central.${NC}"
            fi
        fi

        chmod 660 "$TARGET_PATH"
        chown vold:everybody "$TARGET_PATH" 2>/dev/null || chmod 777 "$TARGET_PATH"
        return 0
    else
        echo ""
        echo "${RED}[✗][ERROR FATAL] Enlace roto. ¡Archivo de datos objetivo no encontrado!${NC}"
        return 1
    fi
}

restore_file() {
    TARGET_PATH=$1
    GAME_NAME=$2

    FILE_NAME=$(basename "$TARGET_PATH")
    if [ "$GAME_NAME" = "FREE FIRE MAX" ]; then
        BACKUP_FILE="${BACKUP_DIR}/${FILE_NAME}_max.bak"
    else
        BACKUP_FILE="${BACKUP_DIR}/${FILE_NAME}_reg.bak"
    fi

    echo ""
    echo "${CYAN}[⚡] REVIRTIENDO CAMBIOS PARA: $GAME_NAME...${NC}"

    if [ -f "$BACKUP_FILE" ]; then
        cp "$BACKUP_FILE" "$TARGET_PATH"
        epic_load
        echo "${YELLOW}[✓][RESTAURADO] Datos originales recuperados desde backup root!${NC}"
        chmod 660 "$TARGET_PATH"
        chown vold:everybody "$TARGET_PATH" 2>/dev/null || chmod 777 "$TARGET_PATH"
        return 0
    elif [ -f "$TARGET_PATH" ]; then
        echo "${BLUE}[ℹ] Backup local no encontrado. Aplicando transformación hash inversa...${NC}"
        sed -i "s/$NEW_STR_1/$OLD_STR_1/g" "$TARGET_PATH"
        sed -i "s/$NEW_STR_GLOO/$OLD_STR_GLOO/g" "$TARGET_PATH"
        epic_load
        echo "${YELLOW}[✓][RESTAURADO] Reversión manual completada con éxito!${NC}"
        return 0
    else
        echo "${RED}[✗][ERROR] Restauración imposible. ¡Archivo del juego completamente ausente!${NC}"
        return 1
    fi
}

while true; do
    clear
     OWNER :  MISBAH MODER
echo "${CYAN}╚═══════════════════════════════════════════╝${NC}""${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
    echo "${PURPLE} ════════════════════════════════════════════════════ ${NC}"
    echo "   ${GREEN}ESTADO DEL SISTEMA:${NC} ${WHITE}LISTO${NC}  |  ${YELLOW}VERSIÓN:${NC} ${WHITE}1.0 (NG MOD)${NC}"
    echo "${PURPLE} ════════════════════════════════════════════════════ ${NC}"
    echo "  ${CYAN}⚡ [ FREE FIRE MAX ] ⚡${NC}"
    echo "   ${WHITE}[1]${NC} Activar ${GREEN}HOLOGRAMA${NC}"
    echo "   ${WHITE}[2]${NC} Activar ${GREEN}GLOO INVISIBLE${NC}"
    echo "   ${WHITE}[3]${NC} ${YELLOW}RESTAURAR DATOS ORIGINALES${NC}"
    echo "${PURPLE}  ──────────────────────────────────────────────────  ${NC}"
    echo "  ${CYAN}⚡ [ FREE FIRE ESTÁNDAR ] ⚡${NC}"
    echo "   ${WHITE}[4]${NC} Activar ${GREEN}HOLOGRAMA${NC}"
    echo "   ${WHITE}[5]${NC} Activar ${GREEN}GLOO INVISIBLE${NC}"
    echo "   ${WHITE}[6]${NC} ${YELLOW}RESTAURAR DATOS ORIGINALES${NC}"
    echo "${PURPLE}  ──────────────────────────────────────────────────  ${NC}"
    echo "   ${WHITE}[7]${NC} ${RED}DESCONECTAR Y SALIR${NC}"
    echo "${PURPLE} ════════════════════════════════════════════════════ ${NC}"
    echo -n " ${YELLOW}⚡ INGRESA COMANDO >> [1-7]: ${NC}"
    read CHOICE

    case $CHOICE in
        1) patch_file "$PATH_MAX" "FREE FIRE MAX" 1 ;;
        2) patch_file "$PATH_MAX" "FREE FIRE MAX" 2 ;;
        3) restore_file "$PATH_MAX" "FREE FIRE MAX" ;;
        4) patch_file "$PATH_REG" "FREE FIRE (ESTÁNDAR)" 1 ;;
        5) patch_file "$PATH_REG" "FREE FIRE (ESTÁNDAR)" 2 ;;
        6) restore_file "$PATH_REG" "FREE FIRE (ESTÁNDAR)" ;;
        7)
            echo ""
            echo "${BLUE}[*] Apagando motor central... ¡Hasta luego!${NC}"
            sleep 1
            exit 0
            ;;
        *)
            echo ""
            echo "${RED}[✗] SELECCIÓN INVÁLIDA. REINICIANDO INTERFAZ...${NC}"
            sleep 1.5
            continue
            ;;
    esac

    echo ""
    echo "${GREEN} ════════════════════════════════════════════════════ ${NC}"
    echo "${GREEN}         PROCESO DE INYECCIÓN COMPLETADO              ${NC}"
    echo "${GREEN} ════════════════════════════════════════════════════ ${NC}"
    echo -n " Presiona [Enter] para volver al menú ng mod..."
    read _ 
done