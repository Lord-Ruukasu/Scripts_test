#!/bin/bash

# Se NÃO houver um terminal associado (como no login do i3), ele espera.
# Se houver um terminal ou for chamado por um script interativo, ele pula o sleep.
if [ "$AUTOSTART" == "true" ]; then
    sleep 2
fi

DAY_WALLPAPERS="/home/lucas/Documentos/Wallpapers/Dia"
NIGHT_WALLPAPERS="/home/lucas/Documentos/Wallpapers/Noite"

HOUR=$(date +%H)

if [ "$HOUR" -ge 6 ] && [ "$HOUR" -lt 18 ]; then
    WALLPAPER_DIR="$DAY_WALLPAPERS"
else
    WALLPAPER_DIR="$NIGHT_WALLPAPERS"
fi

RANDOM_WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" \) | shuf -n 1)

xwallpaper --zoom "$RANDOM_WALLPAPER"
