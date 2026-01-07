#!/bin/bash

ROMS_DIR="/home/lucas/Roms"
CONFIG_FILE="$HOME/.config/jogos_preferencias.conf"
ID="995"

# Workspace exata
WS_GAMES="5:<span foreground='#E6C96A'>Jogos</span>"

# Caminhos dos Aplicativos
DUCKSTATION="/home/lucas/Programas/DuckStation/DuckStation-x64.AppImage"
RETROARCH="/home/lucas/Programas/RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage"
MGBA="mgba-qt"
PPSSPP="PPSSPPSDL"
SAMEBOY="sameboy"

# 1. Configuração visual unificada
# Removido o -p daqui para evitar conflito com os nomes de cada menu abaixo
ROFI_CMD="rofi -dmenu -i"

# 2. PREPARAR LISTA
MENU_APPS="[APP] DuckStation\n[APP] RetroArch\n[APP] MGba\n[APP] PPSSPP\n[APP] Sameboy"
MENU_EDIT="[CONFIG] Editar Preferências (Xed)\n[CONFIG] Resetar Preferência de um Jogo"
MENU_ROMS=$(find "$ROMS_DIR" \
    -path "$ROMS_DIR/Bios" -prune -o \
    -path "$ROMS_DIR/Saves" -prune -o \
    -type f \( -iname "*.zip" -o -iname "*.iso" -o -iname "*.gba" -o -iname "*.sfc" -o -iname "*.bin" -o -iname "*.cue" -o -iname "*.n64" -o -iname "*.nds" -o -iname "*.3ds" -o -iname "*.pbp" -o -iname "*.chd" -o -iname "*.hdi" \) \
    -printf "%P\n" | sort)

# Menu Principal - Removido o emoji do prompt
ESCOLHA=$(echo -e "$MENU_APPS\n$MENU_EDIT\n$MENU_ROMS" | $ROFI_CMD -p "Escolha o Jogo:")

[ -z "$ESCOLHA" ] && exit 0

# 3. SE SEÇÃO DE APPS OU CONFIGURAÇÕES
case "$ESCOLHA" in
    "[APP] DuckStation") i3-msg "workspace \"$WS_GAMES\""; "$DUCKSTATION" & exit 0 ;;
    "[APP] RetroArch")   i3-msg "workspace \"$WS_GAMES\""; "$RETROARCH" & exit 0 ;;
    "[APP] MGba")        i3-msg "workspace \"$WS_GAMES\""; "$MGBA" & exit 0 ;;
    "[APP] PPSSPP")      i3-msg "workspace \"$WS_GAMES\""; "$PPSSPP" & exit 0 ;;
    "[APP] Sameboy")     i3-msg "workspace \"$WS_GAMES\""; "$SAMEBOY" & exit 0 ;;
    "[CONFIG] Editar Preferências (Xed)") xed "$CONFIG_FILE" & exit 0 ;;
    "[CONFIG] Resetar Preferência de um Jogo")
        JOGO_PARA_LIMPAR=$(cut -d'=' -f1 "$CONFIG_FILE" | $ROFI_CMD -p "Resetar:")
        [ -n "$JOGO_PARA_LIMPAR" ] && sed -i "/^$JOGO_PARA_LIMPAR=/d" "$CONFIG_FILE" && dunstify -r $ID "Configuração Removida" "$JOGO_PARA_LIMPAR"
        exit 0 ;;
esac

# 4. LOGICA DE ROMS
CAMINHO_COMPLETO="$ROMS_DIR/$ESCOLHA"
NOME_LIMPO=$(basename "$ESCOLHA")
EMULADOR=$(grep "^$NOME_LIMPO=" "$CONFIG_FILE" | head -n 1 | cut -d'=' -f2)

if [ -z "$EMULADOR" ]; then
    OPCOES="DuckStation\nRetroArch\nMGba\nSameboy\nPPSSPP"
    EMULADOR=$(echo -e "$OPCOES" | $ROFI_CMD -p "Abrir com:")
    [ -z "$EMULADOR" ] && exit 0
    echo "$NOME_LIMPO=$EMULADOR" >> "$CONFIG_FILE"
fi

# 5. EXECUÇÃO DA ROM
dunstify -r $ID -u low -t 2000 "Iniciando" "$NOME_LIMPO"

case "$EMULADOR" in
    "DuckStation") "$DUCKSTATION" "$CAMINHO_COMPLETO" > /dev/null 2>&1 & ;;
    "RetroArch")   "$RETROARCH" -f "$CAMINHO_COMPLETO" > /dev/null 2>&1 & ;;
    "MGba")        "$MGBA" "$CAMINHO_COMPLETO" > /dev/null 2>&1 & ;;
    "Sameboy")     "$SAMEBOY" "$CAMINHO_COMPLETO" > /dev/null 2>&1 & ;;
    "PPSSPP")      "$PPSSPP" "$CAMINHO_COMPLETO" > /dev/null 2>&1 & ;;
esac

sleep 0.5
i3-msg "workspace \"$WS_GAMES\""
