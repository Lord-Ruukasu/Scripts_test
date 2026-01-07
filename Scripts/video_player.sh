#!/bin/bash

VIDEO_DIR="/home/lucas/Vídeos"
ID="994"
# Nome exato da sua workspace com as tags de cor
WORKSPACE="3:<span foreground='#FF7A7A'>Vídeo</span>"

# Configuração visual unificada (usa o que está no seu config.rasi)
ROFI_CMD="rofi -dmenu -i"

# 1. TOGGLE: Se já houver um VLC, mata o processo
if pgrep -x vlc > /dev/null; then
    pkill -9 vlc
    dunstify -r $ID -u low -t 1000 "Vídeo Interrompido"
    exit 0
fi

# 2. LOOP
while :; do
    # Lista arquivos de forma recursiva (subpastas) e filtra extensões
    ESCOLHA=$(find "$VIDEO_DIR" -type f \( -iname "*.mp4" -o -iname "*.mkv" -o -iname "*.avi" -o -iname "*.flv" -o -iname "*.mov" \) -printf "%P\n" | sort | $ROFI_CMD -p "Escolha o Vídeo:")

    # Sai do loop se der Esc
    [ -z "$ESCOLHA" ] && exit 0

    NOME_LIMPO=$(basename "$ESCOLHA")
    dunstify -r $ID -u low -t 3000 "Reproduzindo" "$NOME_LIMPO"

    # vlc com interface, tela cheia e fecha ao terminar
    vlc --fullscreen --play-and-exit "$VIDEO_DIR/$ESCOLHA" > /dev/null 2>&1 &
    
    # Salva o ID do processo do VLC
    VLC_PID=$!

    # Pausa para o hardware (Celeron) iniciar a janela
    sleep 0.5

    # Move o foco para a workspace de vídeo
    i3-msg "workspace \"$WORKSPACE\""

    # O script fica aguardando o VLC fechar para reabrir o rofi
    wait $VLC_PID
done
