#!/usr/bin/env bash

# Configurações de caminhos
P_DIR="$HOME/Programas"
CONFIG_DIR="$HOME/.config"
ROFI_THEME_DIR="$CONFIG_DIR/rofi/pokemon_textboxes_rasi"

# --- DETECÇÃO DE RESOLUÇÃO ---
RES=$(xrandr | grep '*' | awk '{print $1}' | head -n 1)
if [[ "$RES" == "1680x1050" ]]; then
    THEME="$ROFI_THEME_DIR/pokemon_1680_1050.rasi"
else
    THEME="$ROFI_THEME_DIR/pokemon_1366_768.rasi"
fi

# 1. MAPEAMENTO DE NOMES
LISTA_JANELAS=("JANELAS|INTERNAL_ROFI_WINDOW")

LISTA_PASTAS=(
    "DOCS|$HOME/Documentos" "DOWN|$HOME/Downloads" "IMGS|$HOME/Imagens"
    "LIVROS|$HOME/Livros" "MANGAS|$HOME/Mangas" "MUSICS|$HOME/Músicas"
    "ROMS|$HOME/Roms" "SAVES|$HOME/Roms/Saves" "SCRIPTS|$HOME/Scripts"
    "VIDEOS|$HOME/Vídeos" "CONFIG|$CONFIG_DIR" "HOME|$HOME"
)

LISTA_PROGS=(
    "BTOP|xterm -e btop" "FIREFOX|firefox" "THORIUM|Thorium_Browser"
    "TELEGR|org.telegram.desktop" "PAVUCON|org.pulseaudio.pavucontrol"
    "INKSCAP|org.inkscape.Inkscape" "KDENLIV|org.kde.kdenlive"
    "BOTTLES|com.usebottles.bottles" "XED|org.x.editor"
    "PAMAC|org.manjaro.pamac.manager" "AEGISUB|org.aegisub.Aegisub"
    "MGBA|io.mgba.mGBA" "PCMANFM|pcmanfm" "TILED|Tiled-1.11.2_Linux_Qt-6_x86_64"
    "RETROAR|RetroArch-Linux-x86_64" "DUCKST|DuckStation-x64"
    "GBSTUDI|gb-studio-linux" "CITRA|citra-qt" "MELONDS|melonDS-x86_64"
    "DESMUME|desmume-0.9.13-1-anylinux-x86-64" "VLC|vlc" "MPV|mpv" "SCRCPY|scrcpy"
)

# Gera a lista principal e adiciona a opção SAIR
FINAL_LIST=""
for i in "${LISTA_JANELAS[@]}" "${LISTA_PASTAS[@]}" "${LISTA_PROGS[@]}"; do
    FINAL_LIST+="${i%%|*}\n"
done
FINAL_LIST+="SAIR"

while true; do
    CHOICE=$(echo -e "$FINAL_LIST" | rofi -dmenu -i -p "▶" -theme "$THEME" -selected-row 0)
    
    # Sai do script se apertar ESC ou selecionar SAIR
    if [[ -z "$CHOICE" || "$CHOICE" == "SAIR" ]]; then
        exit 0
    fi

    COMBINADA=("${LISTA_JANELAS[@]}" "${LISTA_PASTAS[@]}" "${LISTA_PROGS[@]}")
    ALVO=""
    for item in "${COMBINADA[@]}"; do
        if [[ "${item%%|*}" == "$CHOICE" ]]; then
            ALVO="${item#*|}"
            break
        fi
    done

    if [[ "$ALVO" == "INTERNAL_ROFI_WINDOW" ]]; then
        WS_DATA=$(i3-msg -t get_workspaces | grep -oP '"name":"\K[^"]+')
        MENU_WORKSPACES=""
        declare -A WS_MAP

        while read -r original; do
            apelido=$(echo "$original" | sed -e 's/.*>\([^<]*\)<.*/\1/' -e 's/^[0-9]://' | tr '[:lower:]' '[:upper:]')
            [[ -z "$apelido" ]] && apelido=$(echo "$original" | sed 's/^[0-9]://' | tr '[:lower:]' '[:upper:]')
            
            WS_MAP["$apelido"]="$original"
            MENU_WORKSPACES+="$apelido\n"
        done <<< "$WS_DATA"
        
        # Adiciona a opção VOLTAR no final do submenu de janelas
        MENU_WORKSPACES+="VOLTAR"

        SEL_APELIDO=$(echo -e "$MENU_WORKSPACES" | rofi -dmenu -i -p "▶" -theme "$THEME")

        # Se apertar ESC ou selecionar VOLTAR, volta para o menu principal
        if [[ -z "$SEL_APELIDO" || "$SEL_APELIDO" == "VOLTAR" ]]; then
            continue
        fi

        REAL_NAME="${WS_MAP[$SEL_APELIDO]}"
        i3-msg "workspace \"$REAL_NAME\""
        exit 0
    fi

    # Lógica para pastas (PCManFM) e BTOP (Xterm)
    if [[ "$ALVO" == "$HOME"* ]]; then
        i3-msg "workspace \"4:<span foreground='#7CFFB2'>Files</span>\"; exec pcmanfm \"$ALVO\""
        exit 0
    elif [[ "$CHOICE" == "BTOP" ]]; then
        i3-msg "workspace \"8:<span foreground='#C8D0CC'>Status</span>\"; exec xterm -e btop"
        exit 0
    else
        i3-msg exec "$ALVO"
        exit 0
    fi
done
