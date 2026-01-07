#!/bin/bash

ID="994"
WORKSPACE="3:<span foreground='#FF7A7A'>Vídeo</span>"
ROFI_CMD="rofi -dmenu -i"

# 1. FUNÇÃO TOGGLE
if pgrep -x mpv > /dev/null; then
    pkill -9 mpv
    dunstify -r $ID -u low -t 1500 "YouTube Parado"
    exit 0
fi

# --- LÓGICA DE FILTRO DO CLIPBOARD (BLINDADA) ---
# xargs remove espaços/quebras de linha extras
RAW_CLIP=$(xclip -o -selection clipboard 2>/dev/null | xargs)

# Só entra aqui se for um link real do YouTube começando com http
if [[ "$RAW_CLIP" =~ ^https?://.* ]]; then
    URL="$RAW_CLIP"
    dunstify -r $ID -u low -t 2000 "Link detectado!" "Abrindo opções de formato..."
else
    # 2. PESQUISA OU LINK MANUAL
    QUERY=$(echo "" | $ROFI_CMD -p "Pesquisar ou Colar Link:")
    [ -z "$QUERY" ] && exit 0

    if [[ "$QUERY" == http* ]]; then
        URL=$(echo "$QUERY" | xargs)
    else
        # 3. BUSCA RESULTADOS
        dunstify -r $ID -u low -t 2000 "Buscando..." "$QUERY"
        RESULTADOS=$(yt-dlp "ytsearch10:$QUERY" --get-title --get-id --flat-playlist | sed 'N;s/\n/ [/;s/$/]/')

        SELECIONADO=$(echo "$RESULTADOS" | $ROFI_CMD -p "Selecione o Vídeo:")
        [ -z "$SELECIONADO" ] && exit 0

        VIDEO_ID=$(echo "$SELECIONADO" | grep -o '\[.*\]' | sed 's/[\[]//g;s/[\]]//g' | tail -n 1)
        URL="https://www.youtube.com/watch?v=$VIDEO_ID"
    fi
fi
# --- FIM DA LÓGICA ---

# 4. ESCOLHA DE FORMATO
OPCOES="Áudio\nVídeo (144p)\nVídeo (240p)\nVídeo (360p)\nVídeo (480p)\nVídeo (720p)"
FORMATO=$(echo -e "$OPCOES" | $ROFI_CMD -p "Escolha o Formato:")
[ -z "$FORMATO" ] && exit 0

# 5. DEFINIR QUALIDADE
if [[ "$FORMATO" == *"Áudio"* ]]; then
    QUALIDADE="bestaudio"
    MODO_AUDIO=true
else
    RES=$(echo "$FORMATO" | grep -o '[0-9]\+')
    QUALIDADE="bestvideo[height<=$RES][vcodec^=avc1]+bestaudio/best[height<=$RES]"
    MODO_AUDIO=false
fi

# 6. REPRODUÇÃO
dunstify -r $ID -u low -t 4000 "Carregando..." "Aguarde o streaming..."

if [ "$MODO_AUDIO" = false ]; then
    mpv --no-video-aspect-override --ytdl-format="$QUALIDADE" "$URL" > /dev/null 2>&1 &
    sleep 0.5
    i3-msg "workspace \"$WORKSPACE\""
else
    mpv --no-video --ytdl-format="$QUALIDADE" "$URL" > /dev/null 2>&1 &
fi
