#!/bin/bash

TEMP_FILE="/tmp/redshift_temp"
BRIGHT_FILE="/tmp/redshift_bright"

[[ ! -f $TEMP_FILE ]] && echo "5000" > $TEMP_FILE
[[ ! -f $BRIGHT_FILE ]] && echo "0.7" > $BRIGHT_FILE

CUR_TEMP=$(cat $TEMP_FILE)
CUR_BRIGHT=$(cat $BRIGHT_FILE)

case "$1" in
    temp_up)
        CUR_TEMP=$((CUR_TEMP + 100))
        [[ $CUR_TEMP -gt 6500 ]] && CUR_TEMP=6500
        ;;
    temp_down)
        CUR_TEMP=$((CUR_TEMP - 100))
        [[ $CUR_TEMP -lt 1000 ]] && CUR_TEMP=1000
        ;;
    bright_up)
        CUR_BRIGHT=$(echo "$CUR_BRIGHT + 0.1" | bc)
        if (( $(echo "$CUR_BRIGHT > 1.0" | bc -l) )); then CUR_BRIGHT="1.0"; fi
        ;;
    bright_down)
        CUR_BRIGHT=$(echo "$CUR_BRIGHT - 0.1" | bc)
        if (( $(echo "$CUR_BRIGHT < 0.1" | bc -l) )); then CUR_BRIGHT="0.1"; fi
        ;;
esac

echo "$CUR_TEMP" > $TEMP_FILE
echo "$CUR_BRIGHT" > $BRIGHT_FILE

# 1. Redshift com silenciador de erros e em background total
redshift -P -O "$CUR_TEMP" -b "$CUR_BRIGHT" > /dev/null 2>&1 &

# 2. SUBSTITUA o pkill e o dunstify por esta única linha:
# Usamos o ID fixo 991 (-r 991) para substituir a mensagem instantaneamente
dunstify -r 991 -u low -t 800 "Monitor" "Temp: ${CUR_TEMP}K\nBrilho: ${CUR_BRIGHT}"
