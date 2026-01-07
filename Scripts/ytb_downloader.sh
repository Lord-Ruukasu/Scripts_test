#!/bin/bash

# --- Configurações e Estética ---
DOWNLOAD_DIR="$HOME/Downloads"
MUSIC_DIR="$DOWNLOAD_DIR/Músicas (YT-DLP)"
VIDEO_DIR="$DOWNLOAD_DIR/Vídeos (YT-DLP)"

BLUE='\033[1;34m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[1;36m'
NC='\033[0m'

# --- Verificação de Dependências ---
if ! command -v yt-dlp &> /dev/null; then
    echo -e "${RED} [!] Erro: yt-dlp não instalado.${NC}"
    exit 1
fi

# --- Funções Auxiliares ---

notify() {
    if command -v dunstify &> /dev/null; then
        dunstify -u normal -a "Media Downloader" "$1" "$2"
    elif command -v notify-send &> /dev/null; then
        notify-send -a "Media Downloader" "$1" "$2"
    fi
}

abrir_diretorio() {
    local dir=$1
    if command -v xdg-open &> /dev/null; then
        xdg-open "$dir" &> /dev/null &
    fi
}

verificar_diretorios() {
    [[ ! -d "$MUSIC_DIR" ]] && mkdir -p "$MUSIC_DIR"
    [[ ! -d "$VIDEO_DIR" ]] && mkdir -p "$VIDEO_DIR"
}

banner() {
    clear
    echo -e "${CYAN}┌───────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│      >> MEDIA DOWNLOADER PRO <<       │${NC}"
    echo -e "${CYAN}└───────────────────────────────────────┘${NC}"
}

selecionar_qualidade() {
    echo -e "\n${YELLOW}[#] Selecione a qualidade de vídeo:${NC}"
    echo -e "  ${BLUE}1)${NC} 144p   ${BLUE}2)${NC} 240p   ${BLUE}3)${NC} 360p"
    echo -e "  ${BLUE}4)${NC} 480p   ${BLUE}5)${NC} 720p   ${BLUE}6)${NC} 1080p"
    echo -e "${CYAN}─────────────────────────────────────────${NC}"
    read -p " >> Opção: " QUALITY_OPTION
    case $QUALITY_OPTION in
        1) FORMAT="bv*[height<=144]+ba/b" ;;
        2) FORMAT="bv*[height<=240]+ba/b" ;;
        3) FORMAT="bv*[height<=360]+ba/b" ;;
        4) FORMAT="bv*[height<=480]+ba/b" ;;
        5) FORMAT="bv*[height<=720]+ba/b" ;;
        6) FORMAT="bv*[height<=1080]+ba/b" ;;
        *) echo -e " ${YELLOW}!! Opção inválida. Usando melhor disponível.${NC}"; FORMAT="bv*+ba/b" ;;
    esac
}

baixar_midias() {
    local links=("$@")
    verificar_diretorios
    echo -e "\n${YELLOW}[+] Formato de Saída:${NC}"
    echo -e "  ${BLUE}1)${NC} Vídeo (MP4)"
    echo -e "  ${BLUE}2)${NC} Áudio (MP3)"
    read -p " >> Opção: " DOWNLOAD_TYPE

    if [[ "$DOWNLOAD_TYPE" == "1" ]]; then
        selecionar_qualidade
        for link in "${links[@]}"; do
            echo -e "\n${GREEN}[VÍDEO] Baixando:${NC} $link"
            yt-dlp -f "$FORMAT" --merge-output-format "mp4" --remux-video mp4 -o "$VIDEO_DIR/%(title)s.%(ext)s" "$link"
        done
        notify "Download Concluído" "Vídeo salvo em Vídeos (YT-DLP)"
        abrir_diretorio "$VIDEO_DIR"
    elif [[ "$DOWNLOAD_TYPE" == "2" ]]; then
        for link in "${links[@]}"; do
            echo -e "\n${GREEN}[ÁUDIO] Baixando:${NC} $link"
            yt-dlp --extract-audio --audio-format "mp3" -o "$MUSIC_DIR/%(title)s.%(ext)s" "$link"
        done
        notify "Download Concluído" "Áudio salvo em Músicas (YT-DLP)"
        abrir_diretorio "$MUSIC_DIR"
    fi
}

pesquisar() {
    echo -e "\n${CYAN}[?] Termos de pesquisa:${NC}"
    read -p " >> " SEARCH_TERMS
    [[ -z "$SEARCH_TERMS" ]] && return
    read -p " >> Quantos resultados? [5]: " RESULT_COUNT
    RESULT_COUNT=${RESULT_COUNT:-5}
    TEMP_FILE="/tmp/search_results.txt"
    yt-dlp --get-title --get-id --flat-playlist "ytsearch${RESULT_COUNT}:${SEARCH_TERMS}" > "$TEMP_FILE" 2>/dev/null
    echo -e "\n${BLUE}[*] Resultados encontrados:${NC}"
    sed -n '1~2p' "$TEMP_FILE" | nl -s ") "
    read -p " >> Escolha os números (ex: 1 3): " SELECTIONS
    VIDEO_IDS=()
    for SELECTION in $SELECTIONS; do
        LINE_NUM=$(( SELECTION * 2 ))
        ID=$(sed -n "${LINE_NUM}p" "$TEMP_FILE")
        [[ -n "$ID" ]] && VIDEO_IDS+=("https://www.youtube.com/watch?v=${ID}")
    done
    [[ ${#VIDEO_IDS[@]} -gt 0 ]] && baixar_midias "${VIDEO_IDS[@]}"
}

# --- Loop Principal ---
while true; do
    banner
    echo -e "  ${BLUE}1)${NC} [LINK] Baixar (Vídeo ou Áudio)"
    echo -e "  ${BLUE}2)${NC} [LIST] Baixar Playlist (Vídeo)"
    echo -e "  ${BLUE}3)${NC} [LIST] Baixar Playlist (Áudio)"
    echo -e "  ${BLUE}4)${NC} [FIND] Pesquisar no YouTube"
    echo -e "  ${BLUE}5)${NC} [EXIT] Sair"
    echo -e "${CYAN}───────────────────────────────────────${NC}"
    read -p " >> Opção: " MAIN_OPTION

    case $MAIN_OPTION in
        1)
            read -p " >> Cole o(s) link(s): " -a VIDEO_URLS
            [[ ${#VIDEO_URLS[@]} -gt 0 ]] && baixar_midias "${VIDEO_URLS[@]}"
            ;;
        2)
            read -p " >> Link da Playlist: " PL_URL
            if [[ -n "$PL_URL" ]]; then
                selecionar_qualidade
                verificar_diretorios
                yt-dlp -f "$FORMAT" --merge-output-format "mp4" --remux-video mp4 --yes-playlist -o "$VIDEO_DIR/%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s" "$PL_URL"
                notify "Playlist Concluída" "Vídeos salvos em Vídeos (YT-DLP)"
                abrir_diretorio "$VIDEO_DIR"
            fi
            ;;
        3)
            read -p " >> Link da Playlist: " PL_URL
            if [[ -n "$PL_URL" ]]; then
                verificar_diretorios
                yt-dlp --extract-audio --audio-format "mp3" --yes-playlist -o "$MUSIC_DIR/%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s" "$PL_URL"
                notify "Playlist Concluída" "Músicas salvas em Músicas (YT-DLP)"
                abrir_diretorio "$MUSIC_DIR"
            fi
            ;;
        4) pesquisar ;;
        5) break ;;
        *) sleep 1; continue ;;
    esac

    echo -ne "\n${CYAN} -> Outra operação? (s/n): ${NC}"
    read CONTINUE
    [[ "$CONTINUE" != "s" ]] && break
done
