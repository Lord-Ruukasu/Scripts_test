#!/bin/bash

# Nome da saída
OUTPUT="LVDS-1"

# Verifica o estado atual da saída
STATE=$(xrandr --query | grep "^$OUTPUT" | awk '{print $2}')

if [ "$STATE" = "connected" ]; then
    # Checa se está ativa (tem resolução atribuída)
    if xrandr --query | grep "^$OUTPUT" | grep -q "+0+0"; then
        echo "Saída $OUTPUT está ligada, desligando..."
        xrandr --output "$OUTPUT" --off
    else
        echo "Saída $OUTPUT está desligada, ligando..."
        xrandr --output "$OUTPUT" --auto
    fi
else
    echo "Saída $OUTPUT não está conectada."
fi

