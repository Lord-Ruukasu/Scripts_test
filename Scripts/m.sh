#!/usr/bin/env bash

# Adiciona o modo de resolução 1680x1050
xrandr --newmode "1680x1050_60.00"  146.25  1680 1784 1960 2240  1050 1053 1059 1089 -hsync +vsync
xrandr --addmode VGA-1 "1680x1050_60.00"

# Adiciona o modo de resolução 1440x900
xrandr --newmode "1440x900_60.00"  106.50  1440 1528 1672 1904  900 903 909 934 -hsync +vsync
xrandr --addmode VGA-1 "1440x900_60.00"

# Adiciona o modo de resolução 1280x800
xrandr --newmode "1280x800_60.00"   83.50  1280 1352 1480 1680  800 803 809 831 -hsync +vsync
xrandr --addmode VGA-1 "1280x800_60.00"

# Configura a saída VGA-1 com a resolução 1680x1050 como primária
xrandr --output LVDS-1 --off --output VGA-1 --mode "1680x1050_60.00" --primary

# Exemplo de como alternar para 1440x900 ou 1280x800, caso necessário:
# xrandr --output VGA-1 --mode "1440x900_60.00"
# xrandr --output VGA-1 --mode "1280x800_60.00"

