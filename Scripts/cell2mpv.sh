#!/bin/bash
# Pega o link que o celular acabou de injetar no PC
URL=$(xclip -o -selection clipboard 2>/dev/null)

# Se não tiver link de youtube no clipboard, avisa e sai
if [[ ! "$URL" =~ ^https?://.*youtu.* ]]; then
    dunstify -u low "Erro" "Nenhum link do YouTube no clipboard!"
    exit 1
fi

# Abre direto em 480p/avc1 para economizar seu Celeron
QUALIDADE="bestvideo[height<=480][vcodec^=avc1]+bestaudio/best"
WORKSPACE="3:<span foreground='#FF7A7A'>Vídeo</span>"

dunstify -u low "Celular" "Abrindo vídeo..."
mpv --no-video-aspect-override --ytdl-format="$QUALIDADE" "$URL" > /dev/null 2>&1 &

sleep 0.5
i3-msg "workspace \"$WORKSPACE\""
