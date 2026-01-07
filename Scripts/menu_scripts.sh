#!/usr/bin/env bash

SCRIPTS_DIR="/home/lucas/Scripts"
MENU_TITLE="Menu de Ferramentas:"
# Terminal usado apenas para o Downloader
TERMINAL_BASE="xfce4-terminal --font='Pokemon BW 24'"

OPTIONS=(
    "Gravar Tela|gravar.sh"
    "Conversor Multimídia|conversor.sh"
    "Media Downloader|ytb_downloader.sh"
    "Gestor de Arquivos (7z)|7z.sh"
    "Trocar Wallpaper|wallpaper.sh"
    "Conectar Wi-Fi|wifi.sh"
)

while true; do
    CHOICE=$(for opt in "${OPTIONS[@]}"; do echo "${opt%|*}"; done | rofi -dmenu -i -p "$MENU_TITLE")

    if [[ -z "$CHOICE" ]]; then
        break
    fi

    for opt in "${OPTIONS[@]}"; do
        if [[ "${opt%|*}" == "$CHOICE" ]]; then
            SCRIPT_TO_RUN="${opt#*|}"
            FULL_PATH="$SCRIPTS_DIR/$SCRIPT_TO_RUN"

            # Lógica Individualizada
            case "$SCRIPT_TO_RUN" in
                "ytb_downloader.sh")
                    # Abre o terminal via i3
                    i3-msg exec "$TERMINAL_BASE -e $FULL_PATH"
                    # FECHA O MENU: Sai do script de menu completamente
                    exit 0 
                    ;;
                *)
                    # Roda os demais e volta para o menu (Loop)
                    bash "$FULL_PATH"
                    ;;
            esac
            
            break 
        fi
    done
done
