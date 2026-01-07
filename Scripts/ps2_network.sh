#!/bin/bash
# Script completo para preparar a rede para PS2 (OPL/uLaunchELF)

# Interface e IP
IFACE="enp2s0f2"
IP="192.168.0.1/24"
PS2_IP="192.168.0.10"

# Configura IP IPv4
sudo ip addr flush dev $IFACE
sudo ip addr add $IP dev $IFACE
sudo ip link set $IFACE up
echo "✅ Interface $IFACE configurada com IP $IP para o PS2."

# Reinicia o Samba
sudo systemctl restart smbd
echo "🔄 Samba reiniciado."

# Teste de conexão com o PS2
echo "📡 Testando conexão com PS2 ($PS2_IP)..."
ping -c 3 $PS2_IP
