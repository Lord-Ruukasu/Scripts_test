#!/bin/bash

SINK="@DEFAULT_SINK@"
STEP=5
# ID 992 para não conflitar com o Redshift (991)
NOTIFY_ID=992

# Função para pegar apenas o número do volume (sem o %)
get_volume() {
    pactl get-sink-volume "$SINK" | grep -o '[0-9]\+%' | head -n1 | tr -d '%'
}

is_muted() {
    pactl get-sink-mute "$SINK" | grep -qiE 'yes|sim|true'
}

case "$1" in
    raise)
        pactl set-sink-mute "$SINK" 0
        pactl set-sink-volume "$SINK" +${STEP}%
        VOL=$(get_volume)
        dunstify -u low -r $NOTIFY_ID -h int:value:"$VOL" -t 800 "Volume" "🔊 $VOL%"
        ;;
    lower)
        pactl set-sink-mute "$SINK" 0
        pactl set-sink-volume "$SINK" -${STEP}%
        VOL=$(get_volume)
        dunstify -u low -r $NOTIFY_ID -h int:value:"$VOL" -t 800 "Volume" "🔉 $VOL%"
        ;;
    mute)
        pactl set-sink-mute "$SINK" toggle
        VOL=$(get_volume)
        if is_muted; then
            dunstify -u low -r $NOTIFY_ID -h int:value:0 -t 800 "Volume" "🔇 Muted"
        else
            dunstify -u low -r $NOTIFY_ID -h int:value:"$VOL" -t 800 "Volume" "🔊 $VOL%"
        fi
        ;;
esac
