#!/bin/bash

MUSIC_DIR="/home/lucas/Músicas"
ID="993"

# Configuração visual unificada (usa o que está no seu config.rasi)
ROFI_CMD="rofi -dmenu -i"

# 1. FUNÇÃO TOGGLE: Se o VLC já estiver rodando, mata ele e sai do script
if pgrep -x vlc > /dev/null; then
    pkill -9 vlc
    dunstify -r $ID -u low -t 1000 "Música Parada"
    exit 0
fi

# 2. LOOP DE REPRODUÇÃO
while :; do
    # Seleciona a música via Rofi
    # Usei o find para que, se você criar pastas de álbuns, o Rofi encontre as músicas lá dentro também
    SELECIONADA=$(find "$MUSIC_DIR" -type f \( -iname "*.mp3" -o -iname "*.wav" -o -iname "*.flv" -o -iname "*.ogg" -o -iname "*.m4a" \) -printf "%P\n" | sort | $ROFI_CMD -p "Escolha a Música:")

    # Se cancelar (Esc), sai do loop
    [ -z "$SELECIONADA" ] && exit 0

    # Notificação
    NOME_LIMPO=$(basename "${SELECIONADA%.*}")
    dunstify -r $ID -u low -t 3000 "Tocando Agora" "$NOME_LIMPO"

    # Toca a música usando cvlc (VLC em modo terminal/background)
    # play-and-exit faz o processo fechar ao terminar a música para o loop seguir
    cvlc --play-and-exit "$MUSIC_DIR/$SELECIONADA" > /dev/null 2>&1

    # Quando a música acaba, o loop recomeça e abre o Rofi de novo automaticamente.
done
