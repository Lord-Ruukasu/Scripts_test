#!/usr/bin/env bash

# Configurações de Localização
export LC_TIME=pt_BR.UTF-8

# Caminhos das Configurações
CONFIG_1="$HOME/.config/rofi/pokegear_rasi/pokegear_1680_1050.rasi"
CONFIG_2="$HOME/.config/rofi/pokegear_rasi/pokegear_1680_1050_2.rasi"

# Arquivo de cache persistente (na home para não sumir ao reiniciar, se preferir)
CACHE_FILE="$HOME/.config/rofi/last_location.txt"

obter_pais() {
    # Tenta obter o país apenas se o arquivo não existe ou se tem mais de 24h
    if [[ ! -f "$CACHE_FILE" ]] || [[ $(find "$CACHE_FILE" -mtime +1) ]]; then
        # Tenta a conexão com um timeout curto de 2 segundos
        PAIS_WEB=$(curl -s --max-time 2 https://ipapi.co/country_name/ | tr '[:lower:]' '[:upper:]')
        
        # Só atualiza o arquivo se a resposta for válida (não vazia e sem erro de limite)
        if [[ -n "$PAIS_WEB" ]] && [[ "$PAIS_WEB" != *"TOO MANY"* ]] && [[ "$PAIS_WEB" != *"ERROR"* ]]; then
            echo "$PAIS_WEB" > "$CACHE_FILE"
        fi
    fi

    # Se o arquivo existir (atualizado agora ou antigo), lê dele.
    # Se não existir de jeito nenhum (primeira vez sem net), retorna BRASIL.
    if [[ -f "$CACHE_FILE" ]]; then
        cat "$CACHE_FILE"
    else
        echo "BRASIL"
    fi
}

# Carrega o país uma única vez ao iniciar
PAIS=$(obter_pais)

while true; do
    # --- MENU 1 (Informações) ---
    DIA=$(date +"%A" | tr '[:lower:]' '[:upper:]')
    DATA=$(date +"%d/%m/%y")
    HORA=$(LC_TIME=C date +"%I:%M %p")

    echo -e "$DIA\n$DATA\n$HORA" | rofi -dmenu -config "$CONFIG_1"
    [[ $? -ne 0 ]] && exit

    # --- MENU 2 (País) ---
    echo "" | rofi -dmenu -config "$CONFIG_2" -p "$PAIS"
    [[ $? -ne 0 ]] && exit
done
