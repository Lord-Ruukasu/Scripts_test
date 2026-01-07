#!/usr/bin/env bash

# Escaneia redes
nmcli dev wifi rescan >/dev/null 2>&1

# Coleta redes formatadas para o Rofi
# Formato: [TIPO]  SINAL%  SSID
LISTA_REDES=$(nmcli -t -f SECURITY,SIGNAL,SSID dev wifi list | sed '/^::/d' | awk -F: '
!seen[$3]++ {
    lock = ($1 == "") ? "[A]" : "[P]";
    printf "%s  %3s%%  %s\n", lock, $2, $3
}')

# Seleção via Rofi
ESCOLHA=$(echo "$LISTA_REDES" | rofi -dmenu -i -p "Selecione o Wi-Fi:" -mesg "Escaneando redes próximas...")

# Se cancelar (Esc), sai do script
if [[ -z "$ESCOLHA" ]]; then exit 0; fi

# Extrai o SSID (tudo após os primeiros caracteres de tipo e sinal)
SSID=$(echo "$ESCOLHA" | sed 's/^.*%  //')
TRANCA=$(echo "$ESCOLHA" | awk '{print $1}')

# Tenta conectar
if [ "$TRANCA" == "[A]" ]; then
    notify-send "Wi-Fi" "Conectando a $SSID..."
    nmcli dev wifi connect "$SSID" && notify-send "Wi-Fi" "Conectado!" || notify-send "Wi-Fi" "Falha na conexão"
else
    # Pede a senha via Rofi (modo password esconde os caracteres)
    SENHA=$(rofi -dmenu -password -p "Senha para $SSID:" -mesg "A rede é protegida.")
    
    if [ -n "$SENHA" ]; then
        notify-send "Wi-Fi" "Conectando a $SSID..."
        nmcli dev wifi connect "$SSID" password "$SENHA" && notify-send "Wi-Fi" "Conectado!" || notify-send "Wi-Fi" "Senha incorreta ou falha"
    fi
fi
