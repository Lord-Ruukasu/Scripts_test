#!/usr/bin/env bash
#-----------------------------------------------------------------
# Script   :
# Descrição: 
# Versão   : N/A
# Autor    : Insira_o_nome 
# Data     : 01/12/2024	
# Licença  : GNU/GLP v3.0
#-----------------------------------------------------------------
# Uso:
#-----------------------------------------------------------------

adb shell settings put system user_rotation 1 ; scrcpy --keyboard=uhid --turn-screen-off &
