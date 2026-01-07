#!/bin/bash

# Verifica o estado do LED Scroll Lock e alterna
if xset q | grep "Scroll Lock: *on"; then
    xset -led named "Scroll Lock"  # Desliga o LED
    echo "LED do Scroll Lock desligado."
else
    xset led named "Scroll Lock"    # Liga o LED
    echo "LED do Scroll Lock ligado."
fi

