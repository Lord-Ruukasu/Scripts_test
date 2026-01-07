#!/bin/bash

while true; do
    # 1. Selecionar o alvo
    TARGET=$(find ~/ -maxdepth 2 | rofi -dmenu -i -p "Selecione o alvo:")

    if [ -z "$TARGET" ]; then
        break
    fi

    # Extrair o diretório onde o arquivo/pasta está
    DIR_PAI=$(dirname "$TARGET")
    BASE_TARGET=$(basename "$TARGET")

    # 2. Escolher a Operação
    OP=$(echo -e "Extrair\nCompactar\nVoltar" | rofi -dmenu -i -p "Operação em: $BASE_TARGET")

    case "$OP" in
        "Extrair")
            # Entra na pasta do arquivo e extrai lá dentro
            # Criamos uma pasta com o nome do arquivo (sem extensão) para não bagunçar
            xterm -e bash -c "cd '$DIR_PAI' && 7z x '$BASE_TARGET' -o'${BASE_TARGET%.*}_extraido'; echo 'Concluído!'; sleep 2"
            ;;
        
        "Compactar")
            NOME=$(rofi -dmenu -p "Nome do arquivo (ex: $BASE_TARGET.7z):")
            if [ -n "$NOME" ]; then
                # Entra na pasta do alvo e cria o compactado lá
                xterm -e bash -c "cd '$DIR_PAI' && 7z a '$NOME' '$BASE_TARGET'; echo 'Concluído!'; sleep 2"
            fi
            ;;
        
        "Voltar")
            continue
            ;;
            
        *)
            continue
            ;;
    esac
done
