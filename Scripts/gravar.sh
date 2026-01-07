#!/usr/bin/env bash

# Configurações de exibição e destino
DISPLAY_REAL=${DISPLAY:-":0.0"}
SAVE_DIR="$HOME/Vídeos"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
FILE_NAME="$SAVE_DIR/gravacao_$DATE.mp4"
# O seu monitor específico que você listou:
MONITOR_SOM="alsa_output.pci-0000_00_1b.0.analog-stereo.monitor"

mkdir -p "$SAVE_DIR"

# Menu Rofi (Pokemon BW)
RES_CHOICE=$(echo -e "1680x1050\n1366x768" | rofi -dmenu -p "Resolução:")
[[ -z "$RES_CHOICE" ]] && exit 0

# Execução otimizada para Celeron
# Usando o monitor direto para evitar chiado de microfone
xterm -title "Gravador" -e "ffmpeg -f x11grab \
-framerate 25 \
-video_size $RES_CHOICE \
-i $DISPLAY_REAL \
-f pulse -i $MONITOR_SOM \
-c:v libx264 -preset ultrafast -crf 28 \
-c:a aac -b:a 128k \
-pix_fmt yuv420p \
-y \"$FILE_NAME\""

# Notificação de encerramento
if [[ -s "$FILE_NAME" ]]; then
    notify-send "Gravador" "Vídeo salvo com sucesso!"
fi
