#!/bin/bash

# Extensões permitidas
EXT_VIDEO="mp4|mkv|avi|mov|flv|webm|gif"
EXT_AUDIO="mp3|wav|ogg|m4a|flac"
EXT_IMG="jpg|jpeg|png|bmp|webp"
EXT_ALL="$EXT_VIDEO|$EXT_AUDIO|$EXT_IMG"

while true; do
    # 1. Menu Inicial: Decidir o Modo
    MODO_ESCOLHA=$(echo -e "Arquivo Individual\nLote (Pasta Inteira)\nSair" | rofi -dmenu -i -p "Modo de Conversão:")

    [ "$MODO_ESCOLHA" == "Sair" ] || [ -z "$MODO_ESCOLHA" ] && break

    if [ "$MODO_ESCOLHA" == "Arquivo Individual" ]; then
        MODO="UNICO"
        TARGET=$(find ~/Downloads ~/Vídeos ~/Imagens ~/Músicas ~/Música -maxdepth 2 -type f 2>/dev/null | grep -iE "\.($EXT_ALL)$" | rofi -dmenu -i -p "Selecione o arquivo:")
        [ -z "$TARGET" ] && continue
    else
        MODO="LOTE"
        TARGET=$(find ~/Downloads ~/Vídeos ~/Imagens ~/Músicas ~/Música -maxdepth 1 -type d 2>/dev/null | rofi -dmenu -i -p "Selecione a PASTA:")
        [ -z "$TARGET" ] && continue
    fi

    DIR_PAI=$(dirname "$TARGET")
    BASE_TARGET=$(basename "$TARGET")
    EXTENSAO="${BASE_TARGET##*.}"
    NOME_SEM_EXT="${BASE_TARGET%.*}"

    # 2. Menu de Operações
    if [ "$MODO" == "LOTE" ]; then
        OP=$(echo -e "Vídeos -> MP4\nImagens -> GIF Animado\nÁudios -> MP3\nVoltar" | rofi -dmenu -i -p "Lote em: $BASE_TARGET")
        case "$OP" in
            "Vídeos -> MP4") 
                CMD="for f in *.{mkv,avi,flv,webm,mov}; do [ -f \"\$f\" ] && ffmpeg -i \"\$f\" -c:v libx264 -preset ultrafast -c:a aac \"\${f%.*}.mp4\"; done" 
                ;;
            "Imagens -> GIF Animado") 
                DURACAO=$(rofi -dmenu -p "Duração de cada imagem (ex: 0.5 para meio segundo):")
                [ -z "$DURACAO" ] && DURACAO="0.5"
                # Converte segundos para centésimos (ex: 0.5 * 100 = 50)
                DELAY=$(awk "BEGIN {print $DURACAO * 100}")
                CMD="convert -delay $DELAY -loop 0 *.{jpg,jpeg,png,webp} \"animacao_$(date +%H%M%S).gif\"" 
                ;;
            "Áudios -> MP3") 
                CMD="for f in *.{wav,ogg,m4a,flac}; do [ -f \"\$f\" ] && ffmpeg -i \"\$f\" -acodec libmp3lame -ab 192k \"\${f%.*}.mp3\"; done" 
                ;;
            *) CMD=""; continue ;;
        esac
        WORK_DIR="$TARGET"
    else
        # MODO ÚNICO - Lógica por tipo de arquivo
        if [[ "${EXTENSAO,,}" =~ ^(mp4|mkv|avi|mov|flv|webm|gif)$ ]]; then
            OP=$(echo -e "Extrair Áudio (MP3)\nPara MP4\nPara GIF (Otimizado)\nGIF -> Vídeo (MP4)\nVoltar" | rofi -dmenu -i -p "Vídeo/GIF:")
            case "$OP" in
                "Extrair Áudio (MP3)") CMD="ffmpeg -i \"$TARGET\" -vn -acodec libmp3lame -ab 192k \"$DIR_PAI/${NOME_SEM_EXT}.mp3\"" ;;
                "Para MP4") CMD="ffmpeg -i \"$TARGET\" -c:v libx264 -preset ultrafast -c:a aac \"$DIR_PAI/${NOME_SEM_EXT}_conv.mp4\"" ;;
                "Para GIF (Otimizado)") CMD="ffmpeg -i \"$TARGET\" -vf \"fps=10,scale=320:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse\" \"$DIR_PAI/${NOME_SEM_EXT}.gif\"" ;;
                "GIF -> Vídeo (MP4)") CMD="ffmpeg -i \"$TARGET\" -movflags faststart -pix_fmt yuv420p -vf \"scale=trunc(iw/2)*2:trunc(ih/2)*2\" \"$DIR_PAI/${NOME_SEM_EXT}.mp4\"" ;;
                *) CMD=""; continue ;;
            esac
        elif [[ "${EXTENSAO,,}" =~ ^(mp3|wav|ogg|m4a|flac)$ ]]; then
             OP=$(echo -e "Converter para MP3 (192k)\nConverter para WAV\nVoltar" | rofi -dmenu -i -p "Áudio:")
             case "$OP" in
                "Converter para MP3 (192k)") CMD="ffmpeg -i \"$TARGET\" -acodec libmp3lame -ab 192k \"$DIR_PAI/${NOME_SEM_EXT}_conv.mp3\"" ;;
                "Converter para WAV") CMD="ffmpeg -i \"$TARGET\" \"$DIR_PAI/${NOME_SEM_EXT}.wav\"" ;;
                *) CMD=""; continue ;;
             esac
        elif [[ "${EXTENSAO,,}" =~ ^(jpg|jpeg|png|bmp|webp)$ ]]; then
            OP=$(echo -e "Para WebP\nPara PNG\nPara JPG\nCriar GIF (Estático)\nVoltar" | rofi -dmenu -i -p "Imagem:")
            case "$OP" in
                "Para WebP") CMD="convert \"$TARGET\" \"$DIR_PAI/${NOME_SEM_EXT}.webp\"" ;;
                "Para PNG") CMD="convert \"$TARGET\" \"$DIR_PAI/${NOME_SEM_EXT}.png\"" ;;
                "Para JPG") CMD="convert \"$TARGET\" \"$DIR_PAI/${NOME_SEM_EXT}.jpg\"" ;;
                "Criar GIF (Estático)") CMD="convert \"$TARGET\" \"$DIR_PAI/${NOME_SEM_EXT}.gif\"" ;;
                *) CMD=""; continue ;;
            esac
        fi
        WORK_DIR="$DIR_PAI"
    fi

    # 3. Execução no xterm
    if [ -n "$CMD" ]; then
        xterm -geometry 100x25 -T "Processando: $BASE_TARGET" -e bash -c "cd \"$WORK_DIR\" && $CMD; echo -e '\n--- CONCLUÍDO ---'; sleep 2"
    fi
done
